package syslog4cj.server.impl.net

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.SERVER_SOCKET_BACKLOG_DEFAULT
import syslog4cj.constants.THREAD_LOOP_INTERVAL_DEFAULT
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.impl.AbstractSyslogServer
import syslog4cj.server.common.Session
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPAddress
import std.net.SocketAddress
import std.net.IPSocketAddress
import std.net.SocketTimeoutException
import std.net.SocketException
import std.sync.ReentrantMutex
import std.io.StringReader
import std.io.IOException
import std.io.InputStream
import std.collection.concurrent.ConcurrentHashMap

/**
 * TCP Syslog 服务器实现
 */
public open class TCPNetSyslogServer <: AbstractSyslogServer {
    /**
     * TCP 服务器套接字
     */
    protected var serverSocket: ?TcpServerSocket = None
    
    /**
     * TCP 专用配置
     */
    protected var tcpNetSyslogServerConfig: ?TCPNetSyslogServerConfigIF = None
    
    /**
     * 活动会话映射（套接字 -> 会话）
     */
    protected let sessions = ConcurrentHashMap<TcpSocket, Session>()

    /**
     * 初始化 TCP 服务器
     * 
     * @throws SyslogRuntimeException 配置类型不匹配时抛出
     */
    public open func initialize(): Unit {
        if (let Some(config: TCPNetSyslogServerConfigIF) <- this.syslogServerConfig) {
            if (config.getBacklog() < 1) {
                config.setBacklog(SERVER_SOCKET_BACKLOG_DEFAULT)
            }
            this.tcpNetSyslogServerConfig = config
        } else {
            throw SyslogRuntimeException("config must be of type TCPNetSyslogServerConfig")
        }
    }

    /**
     * 关闭服务器
     */
    public func shutdown(): Unit {
        super.shutdown()
        try {
            if (this.serverSocket.isSome()) {
                if (this.syslogServerConfig.getOrThrow().getShutdownWait() > 0) {
                    sleep(this.syslogServerConfig.getOrThrow().getShutdownWait() * Duration.millisecond)
                }
                this.serverSocket.getOrThrow().close()
            }

            for ((socket, _) in this.sessions) {
                socket.close()
            }
        } catch (ioe: IOException) {
            //
        }
        if (this.thread.isSome()) {
            // TODO
            this.thread.getOrThrow().cancel() 
            this.thread = None
        }
    }

    /**
     * 创建服务器套接字
     * 
     * @return 绑定的 TCP 服务器套接字
     */
    protected func createServerSocket(): TcpServerSocket {
        var newServerSocket: ?TcpServerSocket = None

        if (!this.syslogServerConfig.getOrThrow().getHost().isEmpty()) {
            var hostname: String = this.syslogServerConfig.getOrThrow().getHost()
            if (IPAddress.tryParse(hostname).isNone()) {
                hostname = IPAddress.resolve(hostname)[0].hostName.getOrThrow()
            }

            newServerSocket = TcpServerSocket(
                bindAt: IPSocketAddress(hostname, this.syslogServerConfig.getOrThrow().getPort()))
        } else {
            newServerSocket = TcpServerSocket(
                bindAt: IPSocketAddress("0.0.0.0", this.syslogServerConfig.getOrThrow().getPort()))
        }

        return newServerSocket.getOrThrow()
    }

    /**
     * 服务器主循环
     */
    public func run(): Unit {
        try {
            this.serverSocket = createServerSocket()
            this.serverSocket.getOrThrow().bind()
            this._shutdown = false
        } catch (se: SocketException) {
            throw SyslogRuntimeException(se.message)
        } catch (ioe: IOException) {
            throw SyslogRuntimeException(ioe.message)
        }

        handleInitialize(this)

        while (!this._shutdown) {
            try {
                let socket = this.serverSocket.getOrThrow().accept()
                let config = this.tcpNetSyslogServerConfig.getOrThrow()

                if (config.getTimeout() > 0) {
                    socket.readTimeout = config.getTimeout() * Duration.millisecond
                    socket.writeTimeout = config.getTimeout() * Duration.millisecond
                }

                if ((config.getMaxActiveSockets()) > 0 && (this.sessions.size >= config.getMaxActiveSockets())) {
                    if (config.getMaxActiveSocketsBehavior() == MAX_ACTIVE_SOCKETS_BEHAVIOR_REJECT) {
                        try {
                            socket.close()
                        } catch (e: Exception) {
                            //
                        }
                        continue
                    } else if (config.getMaxActiveSocketsBehavior() == MAX_ACTIVE_SOCKETS_BEHAVIOR_BLOCK) {
                        while (!this._shutdown && this.sessions.size >= config.getMaxActiveSockets() &&
                                !socket.isClosed()) {
                            sleep(THREAD_LOOP_INTERVAL_DEFAULT * Duration.millisecond)
                        }
                    }
                }

                handleSocket(socket)
            } catch (se: SocketException) {
                if ("Socket is already closed" == se.message) {
                    this._shutdown = true
                } else {
                    //
                }
            } catch (ioe: IOException) {
                //
            }
        }

        handleDestroy(this)
    }

    /**
     * 创建套接字处理器工厂方法
     * 
     * @param session 会话对象
     * @param server 服务器实例
     * @param socket 客户端套接字
     * @return 套接字处理器实例
     */
    protected open func createSocketHandler(session: Session, server: SyslogServerIF, socket: TcpSocket): TCPNetSyslogSocketHandler {
        return TCPNetSyslogSocketHandler(session, server, socket)
    }

    /**
     * 处理新套接字连接
     * 
     * @param socket 客户端套接字
     */
    protected func handleSocket(socket: TcpSocket) {
        let session = Session()
        sessions.put(socket, session)
        let handler = createSocketHandler(session, this, socket)
        spawn {
            handler.run()
            sessions.remove(socket)
        }
    }
}

/**
 * TCP Syslog 套接字处理器
 */
public open class TCPNetSyslogSocketHandler {
    /**
     * 关联的服务器实例
     */
    protected let server: SyslogServerIF
    
    /**
     * 客户端套接字
     */
    protected let socket: TcpSocket
    
    /**
     * 客户端会话
     */
    protected let session: Session
    
    /**
     * 客户端地址
     */
    protected let remote: SocketAddress

    /**
     * 创建套接字处理器
     * 
     * @param session 会话对象
     * @param server 服务器实例
     * @param socket 客户端套接字
     */
    public TCPNetSyslogSocketHandler(session: Session, server: SyslogServerIF, socket: TcpSocket) {
        this.session = session
        this.server = server
        this.socket = socket
        this.remote = socket.remoteAddress
    }

    /**
     * 获取输入流
     * 
     * @return 套接字输入流
     */
    protected open func getInputStream(): InputStream {
        return socket
    }

    /**
     * 处理连接的主方法
     */
    public func run() {
        var timeout = false

        try {
            let stringReader = StringReader(getInputStream())

            var line: ?String = stringReader.readln()
            if (line.isSome()) {
                AbstractSyslogServer.handleSessionOpen(session, server, remote)
            }
            while (line.isSome() && !line.getOrThrow().isEmpty()) {
                let event = AbstractSyslogServer.createEvent(this.server.getConfig().getOrThrow(), line.getOrThrow(),
                    remote)
                AbstractSyslogServer.handleEvent(session, server, remote, event)
                line = stringReader.readln()
            }
        } catch (ste: SocketTimeoutException) {
            timeout = true
        } catch (se: SocketException) {
            if (se.message.indexOf("Connection reset by peer.").isNone() &&
                se.message.indexOf("Socket is already closed").isNone()&&
                se.message.indexOf("An existing connection was forcibly closed by the remote host.").isNone()) {
                AbstractSyslogServer.handleException(session, server, remote, se)
            }
        } catch (e: Exception) {
            AbstractSyslogServer.handleException(session, server, remote, e)
        }

        try {
            AbstractSyslogServer.handleSessionClosed(session, server, remote, timeout)
            this.socket.close()
        } catch (e: Exception) {
            AbstractSyslogServer.handleException(session, server, remote, e)
        }
    }
}
