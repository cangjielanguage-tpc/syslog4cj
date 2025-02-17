package syslog4cj.server.impl.net

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.SERVER_SOCKET_BACKLOG_DEFAULT
import syslog4cj.constants.THREAD_LOOP_INTERVAL_DEFAULT
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.impl.AbstractSyslogServer
import syslog4cj.server.impl.TcpSessions
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPAddress
import std.net.IPSocketAddress
import std.net.SocketTimeoutException
import std.net.SocketException
import std.sync.ReentrantMutex
import std.io.StringReader
import std.io.IOException

public open class TCPNetSyslogServer <: AbstractSyslogServer {
    protected  var serverSocket :? TcpServerSocket= None

    protected let sessions : TcpSessions= TcpSessions()
    protected let mtx = ReentrantMutex()

    protected var tcpNetSyslogServerConfig:?TCPNetSyslogServerConfigIF = None

    public func initialize(protocol : String, config : SyslogServerConfigIF) : Unit {
        this.syslogProtocol = protocol
        this.syslogServerConfig = config
        _initialize()
    }
    
    public open func _initialize() : Unit {
        this.tcpNetSyslogServerConfig = None

        
        try {
            this.tcpNetSyslogServerConfig = (this.syslogServerConfig as TCPNetSyslogServerConfigIF).getOrThrow()

        } catch ( ne:NoneValueException) {
            throw SyslogRuntimeException("config must be of type TCPNetSyslogServerConfig")
        }

        if (this.syslogServerConfig .isNone()) {
            throw SyslogRuntimeException("config cannot be null")
        }

        if (this.tcpNetSyslogServerConfig.getOrThrow().getBacklog() < 1) {
            this.tcpNetSyslogServerConfig.getOrThrow().setBacklog(SERVER_SOCKET_BACKLOG_DEFAULT)
        }
    }

    public func getSessions(): TcpSessions {
        return this.sessions
    }

    public func shutdown() : Unit{
        super.shutdown()

        try {
            if (this.serverSocket .isSome()) {
                if (this.syslogServerConfig.getOrThrow().getShutdownWait() > 0) {
                    sleep(this.syslogServerConfig.getOrThrow().getShutdownWait() * Duration.millisecond)
                }

                this.serverSocket.getOrThrow().close()
            }

            synchronized (mtx) {
                var i = this.sessions.getSockets() 

                if (i.isSome()) {
                    var nowthread=i.getOrThrow().next()
                    if(nowthread.isSome()){
                    nowthread.getOrThrow().close() 
                    }
                }
            }

        } catch (ioe:IOException ) {
            //
        }

        if (this.thread.isSome()) {
            // this.thread.getOrThrow().cancel()   //是不是要用future<>用来控制线程
            this.thread = None
        }
    }

    protected func createServerSocket(): TcpServerSocket {
        var newServerSocket :? TcpServerSocket= None

        if (!this.syslogServerConfig.getOrThrow().getHost().isEmpty()) {
            var hostname:String =this.syslogServerConfig.getOrThrow().getHost()
            if(IPAddress.tryParse(hostname).isNone()){
               hostname=IPAddress.resolve(hostname)[0].hostName.getOrThrow()
            }

            newServerSocket=TcpServerSocket(bindAt:IPSocketAddress(hostname,this.syslogServerConfig.getOrThrow().getPort()))
            //newServerSocket = factory.createServerSocket(this.syslogServerConfig.getPort(), this.tcpNetSyslogServerConfig.getBacklog(), inetAddress);

        } else {
            newServerSocket = TcpServerSocket(bindAt:IPSocketAddress("",this.syslogServerConfig.getOrThrow().getPort()))
        }

        return newServerSocket.getOrThrow()
    }

    public func run() : Unit{
        try {
            this.serverSocket = createServerSocket()
            this._shutdown = false

        } catch (se:SocketException) {
            throw SyslogRuntimeException(se.message)

        } catch (ioe:IOException) {
            throw SyslogRuntimeException(ioe.message)
        }

        handleInitialize(this)

        while (!this._shutdown) {
            try {
                var socket :?TcpSocket= this.serverSocket.getOrThrow().accept()

                if (this.tcpNetSyslogServerConfig.getOrThrow().getTimeout() > 0) {
                    socket.getOrThrow().readTimeout=this.tcpNetSyslogServerConfig.getOrThrow().getTimeout()*Duration.millisecond
                    socket.getOrThrow().writeTimeout=socket.getOrThrow().readTimeout
                }

                if ((this.tcpNetSyslogServerConfig.getOrThrow().getMaxActiveSockets()) > 0 && (this.sessions.referHashMap.size >= this.tcpNetSyslogServerConfig.getOrThrow().getMaxActiveSockets())) {
                    if (this.tcpNetSyslogServerConfig.getOrThrow().getMaxActiveSocketsBehavior() == MAX_ACTIVE_SOCKETS_BEHAVIOR_REJECT) {
                        try {
                            socket.getOrThrow().close()

                        } catch (e:Exception ) {
                            //
                        }

                        socket = None

                    } else if (this.tcpNetSyslogServerConfig.getOrThrow().getMaxActiveSocketsBehavior() == MAX_ACTIVE_SOCKETS_BEHAVIOR_BLOCK) {
                        while (!this._shutdown && this.sessions.referHashMap.size >= this.tcpNetSyslogServerConfig.getOrThrow().getMaxActiveSockets() && !socket.getOrThrow().isClosed()) {
                            sleep(THREAD_LOOP_INTERVAL_DEFAULT*Duration.millisecond)
                        }
                    }
                }

                if (socket.isSome()) {
                    let handler = TCPNetSyslogSocketHandler(this.sessions, this, socket.getOrThrow())
                    
                    var fur = spawn{
                      handler.run()
                    }
                }

            } catch (se:SocketException) {
                if ("Socket closed"==se.message) {
                    this._shutdown = true;

                } else {
                    //
                }

            } catch (ioe:IOException ) {
                //
            }
        }

        handleDestroy(this)
    }
}

public class TCPNetSyslogSocketHandler {
    protected var server : SyslogServerIF
    protected var socket : TcpSocket
    protected var sessions : TcpSessions
    protected let mtx = ReentrantMutex()


    public TCPNetSyslogSocketHandler(sessions: TcpSessions,server: SyslogServerIF,socket: TcpSocket) {
        this.sessions = sessions
        this.server = server
        this.socket = socket

        synchronized (mtx) {
            this.sessions.addSocket(socket)
        }
    }

    public func run() {
        var timeout = false

        try {
            let stringReader = StringReader(socket)
            var line :? String= stringReader.readln()

            if (line.isSome()) {
                AbstractSyslogServer.handleSessionOpen(this.sessions, this.server, this.socket)
            }

            while (line.isSome() && !line.getOrThrow().isEmpty()) {
                var event : SyslogServerEventIF=AbstractSyslogServer.createEvent(this.server.getConfig().getOrThrow(), line.getOrThrow(), this.socket.remoteAddress)

                AbstractSyslogServer.handleEvent(this.sessions, this.server, this.socket, event)

                line = stringReader.readln()
            }

        } catch (ste:SocketTimeoutException) {
            timeout = true

        } catch (se:SocketException) {
            AbstractSyslogServer.handleException(this.sessions, this.server, this.socket.remoteAddress, se)

            if ("Socket closed"==se.message) {
                //

            } else {
                //
            }

        } catch (ioe:IOException ) {
            AbstractSyslogServer.handleException(this.sessions, this.server, this.socket.remoteAddress, ioe)
        }

        try {
            AbstractSyslogServer.handleSessionClosed(this.sessions, this.server, this.socket, timeout);
            this.sessions.removeSocket(this.socket)
            this.socket.close()

        } catch (ioe:IOException) {
            AbstractSyslogServer.handleException(this.sessions, this.server, this.socket.remoteAddress, ioe)
        }
    }
}