package syslog4cj.server.impl

import syslog4cj.server.impl.event.StructuredSyslogServerEvent
import syslog4cj.server.impl.event.SyslogServerEvent
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import syslog4cj.server.common.SyslogServerSessionEventHandlerIF
import syslog4cj.server.common.SyslogServerSessionlessEventHandlerIF
import syslog4cj.server.common.Session
import syslog4cj.common.SyslogUtility
import std.net.SocketAddress
import std.net.UdpSocket
import std.collection.Map
import std.sync.*
import std.collection.HashMap
import std.net.TcpSocket
import std.net.TcpServerSocket
import std.reflect.TypeInfo

public abstract class AbstractSyslogServer <: SyslogServerIF {
    protected var syslogProtocol: String = String.empty
    protected var syslogServerConfig: ?SyslogServerConfigIF = None
    protected var thread: ?Future<Unit> = None

    protected var _shutdown: Bool = false

    public func initialize(protocol: String, config: SyslogServerConfigIF): Unit {
        this.syslogProtocol = protocol
        this.syslogServerConfig = config
        initialize()
    }

    public func getProtocol(): String {
        return this.syslogProtocol
    }

    public func getConfig(): ?SyslogServerConfigIF {
        return this.syslogServerConfig
    }

    public func initialize(): Unit

    public open func shutdown(): Unit {
        this._shutdown = true
    }

    public override func getThread() {
        return this.thread
    }

    public func setThread(thread: Future<Unit>): Unit {
        this.thread = thread
    }

    protected static func isStructuredMessage(receiveData: Array<Byte>): Bool {
        var receiveDataString: String = String.fromUtf8(receiveData)
        var isStructuredMessage: Bool = isStructuredMessage(receiveDataString)
        return isStructuredMessage
    }

    protected static func isStructuredMessage(receiveData: String): Bool {
        var idx: ?Int64 = receiveData.indexOf(">")

        print("get date:${receiveData}")

        if (idx.isSome()) {
            // If there's a numerical VERSION field after the <priority>, return true.
            if (receiveData.size > idx.getOrThrow() + 1 && receiveData[idx.getOrThrow() + 1].isAsciiNumber()) {
               return true
            }
        }

        return false
    }

    protected static func createEvent(serverConfig: SyslogServerConfigIF, lineBytes: Array<Byte>,
        lineBytesLength: Int64, inetAddr: SocketAddress): SyslogServerEventIF {
        var event: ?SyslogServerEventIF = None;
        if (serverConfig.isUseStructuredData() && AbstractSyslogServer.isStructuredMessage(lineBytes)) {
            event = StructuredSyslogServerEvent(lineBytes, lineBytesLength, SyslogUtility.getIPAddress(inetAddr))

            if (serverConfig.getDateTimeFormatter().isSome()) {
                (event as StructuredSyslogServerEvent).getOrThrow().setDateTimeFormatter(
                    serverConfig.getDateTimeFormatter().getOrThrow().format)
            }
        } else {
            let e = SyslogServerEvent.createSyslogServerEvent(lineBytes, lineBytesLength, SyslogUtility.getIPAddress(inetAddr))
            event = e
        }

        return event.getOrThrow()
    }

    protected static func createEvent(serverConfig: SyslogServerConfigIF, line: String, inetAddr: SocketAddress): SyslogServerEventIF {
        var event: ?SyslogServerEventIF = None

        if (serverConfig.isUseStructuredData() && AbstractSyslogServer.isStructuredMessage(line)) {
            event = StructuredSyslogServerEvent(line, SyslogUtility.getIPAddress(inetAddr))
        } else {
            let e = SyslogServerEvent.createSyslogServerEvent(line, SyslogUtility.getIPAddress(inetAddr))
            event = e
        }

        return event.getOrThrow()
    }

    public static func handleInitialize(syslogServer: SyslogServerIF): Unit {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler: ?SyslogServerEventHandlerIF = eventHandlers[i]

            try {
                eventHandler.getOrThrow().initialize(syslogServer)
            } catch (e: Exception) {
                //
            }
        }
    }

    public static func handleDestroy(syslogServer: SyslogServerIF) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler: ?SyslogServerEventHandlerIF = eventHandlers[i] as SyslogServerEventHandlerIF

            try {
                eventHandler.getOrThrow().destroy(syslogServer)
            } catch (e: Exception) {
                //
            }
        }
    }

    public static func handleSessionOpen(session: Session, syslogServer: SyslogServerIF, remote: SocketAddress) {
        let eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()
        for (eventHandler in eventHandlers) {
            match (eventHandler) {
                case eventHandler: SyslogServerSessionEventHandlerIF =>
                    ()
                    try {
                        eventHandler.sessionOpened(session, syslogServer, remote)
                    } catch (e: Exception) {
                        try {
                            eventHandler.exception(session, syslogServer, remote, e)
                        } catch (e: Exception) {
                            //
                        }
                    }
                case _ => ()
            }
        }
    }

    public static func handleSessionClosed(session: Session, syslogServer: SyslogServerIF, remote: SocketAddress,
        timeout: Bool) {
        let eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()
        for (eventHandler in eventHandlers) {
            match (eventHandler) {
                case eventHandler: SyslogServerSessionEventHandlerIF =>
                    ()
                    try {
                        eventHandler.sessionClosed(session, syslogServer, remote, timeout)
                    } catch (e: Exception) {
                        try {
                            eventHandler.exception(session, syslogServer, remote, e)
                        } catch (e: Exception) {
                            //
                        }
                    }
                case _ => ()
            }
        }
    }

    public static func handleEvent(session: ?Session, syslogServer: SyslogServerIF, remote: SocketAddress,
        event: SyslogServerEventIF) {
        let eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()
        for (eventHandler in eventHandlers) {
            match (eventHandler) {
                case eventHandler: SyslogServerSessionEventHandlerIF =>
                    ()
                    try {
                        eventHandler.event(session, syslogServer, remote, event)
                    } catch (e: Exception) {
                        try {
                            eventHandler.exception(session, syslogServer, remote, e)
                        } catch (e: Exception) {
                            //
                        }
                    }

                case eventHandler: SyslogServerSessionlessEventHandlerIF =>
                    ()
                    try {
                        eventHandler.event(syslogServer, remote, event)
                    } catch (e: Exception) {
                        try {
                            eventHandler.exception(syslogServer, remote, e)
                        } catch (e: Exception) {
                            //
                        }
                    }
                case _ => ()
            }
        }
    }

    public static func handleException(session: ?Session, syslogServer: SyslogServerIF, remote: ?SocketAddress,
        exception: Exception) {
        let eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()
        for (eventHandler in eventHandlers) {
            match (eventHandler) {
                case eventHandler: SyslogServerSessionEventHandlerIF =>
                    ()
                    try {
                        eventHandler.exception(session.getOrThrow(), syslogServer, remote, exception)
                    } catch (_: Exception) {}

                case eventHandler: SyslogServerSessionlessEventHandlerIF =>
                    ()
                    try {
                        eventHandler.exception(syslogServer, remote, exception)
                    } catch (_: Exception) {}

                case _ => ()
            }
        }
    }
}
