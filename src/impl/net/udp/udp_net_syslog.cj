package syslog4cj.impl.net.udp

import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.net.AbstractNetSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.net.UdpSocket
import std.net.SocketException
import std.net.IPSocketAddress
import std.sync.ReentrantMutex

/**
 * UDPNetSyslog类
 */
public class UDPNetSyslog <: AbstractNetSyslog {
    private let lock = ReentrantMutex()

    protected var socket: ?UdpSocket = None

    /**
     * 初始化
     */
    public override func initialize(): Unit {
        super.initialize()
        createDatagramSocket(true)
    }

    /**
     * 创建数据报套接字
     * @param initialize 是否初始化
     */
    protected func createDatagramSocket(initialize: Bool) {
        synchronized(lock) {
            try {
                let s = UdpSocket(bindAt: 0)
                s.bind()
                this.socket = s
            } catch (se: SocketException) {
                if (initialize) {
                    if (this.syslogConfig.getOrThrow().isThrowExceptionOnInitialize()) {
                        throw SyslogRuntimeException(se.toString())
                    }
                } else {
                    throw SyslogRuntimeException(se.toString())
                }
            }

            if (this.socket.isNone()) {
                throw SyslogRuntimeException("Cannot seem to get a Datagram socket")
            }
        }
    }

    /**
     * 刷新
     */
    public override func flush() {
        shutdown()
        createDatagramSocket(true)
    }

    /**
     * 关闭
     */
    public override func shutdown() {
        this.socket?.close()
        this.socket = None
    }

    /**
     * 写入日志
     * @param level 日志级别
     * @param message 日志消息
     */
    public override func write(level: Int64, message: Array<Byte>) {
        if (this.socket.isNone()) {
            createDatagramSocket(false)
        }
        let hostAddress = getHostAddress()
        var attempts = 0
        let _config = this.netSyslogConfig.getOrThrow()
        while (attempts != -1 && attempts < (_config.getWriteRetries() + 1)) {
            try {
                this.socket.getOrThrow().sendTo(IPSocketAddress(hostAddress, _config.getPort()), message)
                attempts = -1
            } catch (se: SocketException) {
                if (attempts == (_config.getWriteRetries() + 1)) {
                    throw SyslogRuntimeException(se.toString())
                }
            }
        }
    }

    /**
     * 获取日志Writer
     * @return 日志Writer
     */
    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    /**
     * 归还日志Writer
     * @param syslogWriter 日志Writer
     */
    public func returnWriter(syslogWriter: AbstractSyslogWriter) {
        //
    }
}
