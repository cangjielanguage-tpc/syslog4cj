package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.impl.AbstractSyslog
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.SHUTDOWN_INTERVAL
import std.net.TcpSocket
import std.net.StreamingSocket
import std.io.OutputStream
import std.net.IPAddress
import std.net.IPSocketAddress
import std.net.SocketKeepAliveConfig
import std.time.DateTime
import std.sync.ReentrantMutex

/**
 * TCPNetSyslogWriter类
 */
public open class TCPNetSyslogWriter <: AbstractSyslogWriter {
    protected var tcpNetSyslog: ?TCPNetSyslog = None

    protected var socket: ?TcpSocket = None

    protected var tcpNetSyslogConfig: ?TCPNetSyslogConfigIF = None

    protected var lastSocketCreationTimeMs = 0

    /**
     * 构造函数
     */
    public init() {
        //
    }

    /**
     * 初始化
     * @param abstractSyslog Syslog实例
     */
    public override func initialize(abstractSyslog: AbstractSyslog) {
        super.initialize(abstractSyslog)
        this.tcpNetSyslog = (abstractSyslog as TCPNetSyslog)
        this.tcpNetSyslogConfig = (this.tcpNetSyslog.getOrThrow().getConfig() as TCPNetSyslogConfigIF)
    }

    /**
     * 获取输出流
     * @return 输出流
     */
    protected open func getOutput(): OutputStream {
        return this.socket.getOrThrow()
    }

    /**
     * 创建套接字
     * @param hostAddress 主机地址
     * @param port 端口号
     * @param keepalive 是否保持连接
     * @return TcpSocket实例
     */
    protected open func createSocket(hostAddress: IPAddress, port: UInt16, keepalive: Bool) {
        let newSocket = TcpSocket(IPSocketAddress(hostAddress, port))
        let _config = this.tcpNetSyslogConfig.getOrThrow()

        if (_config.isSoLinger()) {
            newSocket.linger = _config.getSoLingerSeconds() * Duration.second
        }

        if (_config.isKeepAlive() && keepalive) {
            newSocket.keepAlive = SocketKeepAliveConfig()
        }
        newSocket.connect()
        return newSocket
    }

    /**
     * 获取套接字
     * @return TcpSocket实例
     */
    protected func getSocket() {
        if (this.socket.isSome()) {
            let freshConnectionInterval = this.tcpNetSyslogConfig.getOrThrow().getFreshConnectionInterval()
            if (freshConnectionInterval > 0) {
                let currentTimeMs = DateTime.now().toUnixTimeStamp().toMilliseconds()

                if ((currentTimeMs - lastSocketCreationTimeMs) >= freshConnectionInterval) {
                    closeSocket(this.socket.getOrThrow())
                }
            } else {
                return this.socket
            }
        }

        if (this.socket.isNone()) {
            lastSocketCreationTimeMs = 0
            try {
                let hostAddress = this.tcpNetSyslog.getOrThrow().getHostAddress()
                this.socket = createSocket(hostAddress, this.syslog.getOrThrow().getConfig().getPort(),
                    this.tcpNetSyslogConfig.getOrThrow().isPersistentConnection())
                lastSocketCreationTimeMs = DateTime.now().toUnixTimeStamp().toMilliseconds()
            } catch (e: Exception) {
                throw SyslogRuntimeException(e.toString())
            }
        }

        return this.socket
    }

    /**
     * 关闭套接字
     * @param socketToClose 要关闭的套接字
     */
    protected func closeSocket(socketToClose: ?TcpSocket) {
        if (socketToClose.isNone()) {
            return
        }

        try {
            socketToClose.getOrThrow().close()
        } catch (e: Exception) {
            throw SyslogRuntimeException(e.toString())
        } finally {
            if (this.socket == socketToClose) {
                this.socket = None
            }
        }
    }

    /**
     * 写入日志
     * @param message 日志消息
     */
    public override func write(message: Array<Byte>) {
        var currentSocket: ?TcpSocket = None
        var attempts = 0
        let _config = this.tcpNetSyslogConfig.getOrThrow()
        while (attempts != -1 && attempts < (_config.getWriteRetries() + 1)) {
            try {
                currentSocket = getSocket().getOrThrow {
                    throw SyslogRuntimeException("No socket available")
                }
                var frameHeader = ""
                if (_config.isUseOctetCounting()) {
                    frameHeader = "${message.size} "
                }

                if (_config.isSetBufferSize()) {
                    currentSocket.getOrThrow().sendBufferSize = message.size + frameHeader.size
                }

                let output = getOutput()
                output.write(frameHeader.toArray())
                output.write(message)

                if (!_config.isUseOctetCounting()) {
                    let delimiterSequence = _config.getDelimiterSequence()
                    if (!delimiterSequence.isEmpty()) {
                        output.write(delimiterSequence)
                    }
                }

                this.syslog.getOrThrow().setBackLogStatus(false)

                attempts = -1

                if (!_config.isPersistentConnection()) {
                    closeSocket(currentSocket)
                }
            } catch (ioe: Exception) {
                attempts++
                closeSocket(currentSocket)

                if (attempts >= (_config.getWriteRetries() + 1)) {
                    throw SyslogRuntimeException(ioe.toString())
                }
            }
        }
    }

    /**
     * 刷新
     */
    public func flush(): Unit {
        synchronized(lock) {
            if (this.socket.isNone()) {
                return
            }

            if (this.syslogConfig.getOrThrow().isThreaded()) {
                this.shutdown()
                this.syslog.getOrThrow().createWriterThread(this)
            } else {
                closeSocket(this.socket)
            }
        }
    }

    /**
     * 关闭
     */
    public func shutdown(): Unit {
        synchronized(lock) {
            this.isShutdown = true

            if (this.syslogConfig.getOrThrow().isThreaded()) {
                let timeStart = DateTime.now().toUnixTimeStamp().toMilliseconds()
                var done = false

                while (!done) {
                    if (this.socket.isNone() || this.socket.getOrThrow().isClosed()) {
                        done = true
                    } else {
                        let now = DateTime.now().toUnixTimeStamp().toMilliseconds()

                        if (now > (timeStart + this.tcpNetSyslogConfig.getOrThrow().getMaxShutdownWait())) {
                            closeSocket(this.socket)
                            this.thread?.cancel()
                            done = true
                        }

                        if (!done) {
                            sleep(SHUTDOWN_INTERVAL * Duration.millisecond)
                        }
                    }
                }
            } else {
                if (this.socket.isNone() || this.socket.getOrThrow().isClosed()) {
                    return
                }

                closeSocket(this.socket)
            }
        }
    }

    /**
     * 运行完成
     */
    protected func runCompleted() {
        closeSocket(this.socket)
    }
}
