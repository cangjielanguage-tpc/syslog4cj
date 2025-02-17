package syslog4cj.server.impl

import syslog4cj.server.impl.event.StructuredSyslogServerEvent
import syslog4cj.server.impl.event.SyslogServerEvent
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import syslog4cj.server.common.SyslogServerSessionEventHandlerIF
import syslog4cj.server.common.SyslogServerSessionlessEventHandlerIF
import std.net.SocketAddress
import std.net.UdpSocket
import std.collection.Map
import std.sync.*
import std.collection.HashMap
import std.net.TcpSocket
import std.net.TcpServerSocket

public abstract class AbstractSyslogServer <: SyslogServerIF {
    protected var syslogProtocol: String = String.empty
    protected var syslogServerConfig: ?SyslogServerConfigIF = None
    protected var thread: ?Thread = None

    protected var _shutdown: Bool = false

    public func initialize(protocol: String, config: ?SyslogServerConfigIF): Unit {
        this.syslogProtocol = protocol
        this.syslogServerConfig = config
        _initialize()
    }

    public func getProtocol(): String {
        return this.syslogProtocol
    }

    public func getConfig(): ?SyslogServerConfigIF {
        return this.syslogServerConfig
    }

    public func _initialize(): Unit

    public open func shutdown(): Unit {
        this._shutdown = true
    }

    public func getThread(): ?Thread {
        return this.thread;
    }

    public func setThread(thread: Thread): Unit {
        this.thread = thread
    }

    protected static func isStructuredMessage(receiveData: Array<Byte>): Bool {
        var receiveDataString: String = receiveData.toString()
        var isStructuredMessage: Bool = isStructuredMessage(receiveDataString)
        return isStructuredMessage
    }

    protected static func isStructuredMessage(receiveData: String): Bool {
        var idx: ?Int64 = receiveData.indexOf(">")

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
            event = StructuredSyslogServerEvent(lineBytes, lineBytesLength, inetAddr)

            if (serverConfig.getDateTimeFormatter().isSome()) {
                (event as StructuredSyslogServerEvent).getOrThrow().setDateTimeFormatter(
                    serverConfig.getDateTimeFormatter().getOrThrow().format)
            }
        } else {
            event = SyslogServerEvent(lineBytes, lineBytesLength, inetAddr)
        }

        return event.getOrThrow()
    }

    protected static func createEvent(serverConfig: SyslogServerConfigIF, line: String, inetAddr: SocketAddress): SyslogServerEventIF {
        var event: ?SyslogServerEventIF = None

        if (serverConfig.isUseStructuredData() && AbstractSyslogServer.isStructuredMessage(line)) {
            event = StructuredSyslogServerEvent(line, inetAddr)
        } else {
            event = SyslogServerEvent(line, inetAddr)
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

    public static func handleSessionOpen(sessions: TcpSessions, syslogServer: SyslogServerIF, socket: TcpSocket) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler: SyslogServerEventHandlerIF = eventHandlers[i]

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                try {
                    var session = (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().sessionOpened(
                        syslogServer, socket.remoteAddress)
                    if (session.isSome()) {
                        sessions.addSession(socket, eventHandler, session.getOrThrow())
                    }
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(None, syslogServer,
                            socket.remoteAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            }
        }
    }

    public static func handleSessionOpen(sessions: UdpSessions, syslogServer: SyslogServerIF, socket: UdpSocket) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler: SyslogServerEventHandlerIF = eventHandlers[i]

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                try {
                    var session = (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().sessionOpened(
                        syslogServer, socket.remoteAddress)
                    if (session.isSome()) {
                        sessions.addSession(_UdpSocket(socket), eventHandler, session.getOrThrow())
                    }
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(None, syslogServer,
                            socket.remoteAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            }
        }
    }

    public static func handleSessionClosed(sessions: TcpSessions, syslogServer: SyslogServerIF, socket: TcpSocket,
        timeout: Bool) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()
        for (i in 0..eventHandlers.size) {
            var eventHandler = eventHandlers[i]

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                var session = sessions.getSession(socket, eventHandler)
                try {
                    (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().sessionClosed(session, syslogServer,
                        socket.remoteAddress, timeout)
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(session, syslogServer,
                            socket.remoteAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            }
        }
    }

    public static func handleSessionClosed(sessions: UdpSessions, syslogServer: SyslogServerIF, socket: UdpSocket,
        timeout: Bool) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()
        for (i in 0..eventHandlers.size) {
            var eventHandler = eventHandlers[i]

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                var session = sessions.getSession(_UdpSocket(socket), eventHandler)
                try {
                    (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().sessionClosed(session, syslogServer,
                        socket.remoteAddress, timeout)
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(session, syslogServer,
                            socket.remoteAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            }
        }
    }

    public static func handleEvent(sessions: ?TcpSessions, syslogServer: SyslogServerIF, socket: TcpSocket,
        event: SyslogServerEventIF) {
        handleEvent(sessions, syslogServer, socket, socket.remoteAddress, event)
    }

    public static func handleEvent(sessions: ?UdpSessions, syslogServer: SyslogServerIF, socket: UdpSocket,
        event: SyslogServerEventIF) {
        handleEvent(sessions, syslogServer, socket, socket.remoteAddress.getOrThrow(), event)
    }

    protected static func handleEvent(sessions: ?TcpSessions, syslogServer: SyslogServerIF, socket: ?TcpSocket,
        socketAddress: SocketAddress, event: SyslogServerEventIF) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler = eventHandlers[i]

            var session: ?Object = None
            if (sessions.isSome() && socket.isSome()) {
                session = sessions.getOrThrow().getSession(socket.getOrThrow(), eventHandler)
            }

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                try {
                    (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().event(session.getOrThrow(),
                        syslogServer, socketAddress, event)
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(session.getOrThrow(),
                            syslogServer, socketAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            } else if (eventHandler is SyslogServerSessionlessEventHandlerIF) {
                try {
                    (eventHandler as SyslogServerSessionlessEventHandlerIF).getOrThrow().event(syslogServer,
                        socketAddress, event)
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionlessEventHandlerIF).getOrThrow().exception(syslogServer,
                            socketAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            }
        }
    }

    protected static func handleEvent(sessions: ?UdpSessions, syslogServer: SyslogServerIF, socket: ?UdpSocket,
        socketAddress: SocketAddress, event: SyslogServerEventIF) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler = eventHandlers[i]

            var session: ?Object = None
            if (sessions.isSome() && socket.isSome()) {
                session = sessions.getOrThrow().getSession(_UdpSocket(socket.getOrThrow()), eventHandler)
            }

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                try {
                    (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().event(session.getOrThrow(),
                        syslogServer, socketAddress, event)
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(session.getOrThrow(),
                            syslogServer, socketAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            } else if (eventHandler is SyslogServerSessionlessEventHandlerIF) {
                try {
                    (eventHandler as SyslogServerSessionlessEventHandlerIF).getOrThrow().event(syslogServer,
                        socketAddress, event)
                } catch (e: Exception) {
                    try {
                        (eventHandler as SyslogServerSessionlessEventHandlerIF).getOrThrow().exception(syslogServer,
                            socketAddress, e)
                    } catch (e: Exception) {
                        //
                    }
                }
            }
        }
    }

    public static func handleException(session: ?Object, syslogServer: SyslogServerIF, socketAddress: SocketAddress,
        exception: Exception) {
        var eventHandlers = syslogServer.getConfig().getOrThrow().getEventHandlers()

        for (i in 0..eventHandlers.size) {
            var eventHandler = eventHandlers.get(i)

            if (eventHandler is SyslogServerSessionEventHandlerIF) {
                try {
                    (eventHandler as SyslogServerSessionEventHandlerIF).getOrThrow().exception(session, syslogServer,
                        socketAddress, exception)
                } catch (e: Exception) {
                    //
                }
            } else if (eventHandler is SyslogServerSessionlessEventHandlerIF) {
                try {
                    (eventHandler as SyslogServerSessionlessEventHandlerIF).getOrThrow().exception(syslogServer,
                        socketAddress, exception)
                } catch (e: Exception) {
                    //
                }
            }
        }
    }
}

public class TcpSessions {
    public static let mtx = ReentrantMutex()

    public var referHashMap: HashMap<TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>>

    init() {
        referHashMap = HashMap<TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>>()
    }

    init(elements: Collection<(TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>)>) {
        referHashMap = HashMap<TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(elements)
    }

    init(elements: Array<(TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>)>) {
        referHashMap = HashMap<TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(elements)
    }

    init(capacity: Int64) {
        referHashMap = HashMap<TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(capacity)
    }

    init(size: Int64, initElement: (Int64) -> (TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>)) {
        referHashMap = HashMap<TcpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(size, initElement)
    }

    public func addSocket(socket: TcpSocket): Unit {
        synchronized(mtx) {
            referHashMap.put(socket, HashMap())
        }
    }

    public func getSockets(): ?Iterator<TcpSocket> {
        if (referHashMap.size > 0) {
            var tempCollection = referHashMap.keys()
            var iterator = ArrayIterator<TcpSocket>(tempCollection.toArray()).iterator()
            return iterator
        } else {
            return None
        }
    }

    public func addSession(socket: TcpSocket, eventHandler: SyslogServerEventHandlerIF, session: Object): Unit {
        synchronized(mtx) {
            var handlerMap = getHandlerMap(socket)

            if (handlerMap.isNone()) {
                handlerMap = HashMap()
            }

            handlerMap.getOrThrow().put(eventHandler, session)
        }
    }

    public func removeSocket(socket: TcpSocket): Unit {
        synchronized(mtx) {
            var handlerMap = getHandlerMap(socket)

            if (handlerMap.isSome()) {
                handlerMap.getOrThrow().clear()
            }
        }
    }

    protected func getHandlerMap(socket: TcpSocket): ?Map<SyslogServerEventHandlerIF, Object> {
        var handlerMap: ?Map<SyslogServerEventHandlerIF, Object> = None

        if (referHashMap.contains(socket)) {
            handlerMap = referHashMap.get(socket).getOrThrow()
        }

        return handlerMap
    }

    public func getSession(socket: TcpSocket, eventHandler: SyslogServerEventHandlerIF): Object {
        synchronized(mtx) {
            var handlerMap = getHandlerMap(socket).getOrThrow()
            var session: Object = handlerMap.get(eventHandler).getOrThrow()

            return session
        }
    }
}

public class UdpSessions {
    public static let mtx = ReentrantMutex()

    public var referHashMap: HashMap<_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>>

    init() {
        referHashMap = HashMap<_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>>()
    }

    init(elements: Collection<(_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>)>) {
        referHashMap = HashMap<_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(elements)
    }

    init(elements: Array<(_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>)>) {
        referHashMap = HashMap<_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(elements)
    }

    init(capacity: Int64) {
        referHashMap = HashMap<_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(capacity)
    }

    init(size: Int64, initElement: (Int64) -> (_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>)) {
        referHashMap = HashMap<_UdpSocket, HashMap<SyslogServerEventHandlerIF, Object>>(size, initElement)
    }

    public func addSocket(socket: _UdpSocket): Unit {
        synchronized(mtx) {
            referHashMap.put(socket, HashMap())
        }
    }

    public func getSockets(): ?Iterator<_UdpSocket> {
        if (referHashMap.size > 0) {
            var tempCollection = referHashMap.keys()
            var iterator = ArrayIterator<_UdpSocket>(tempCollection.toArray()).iterator()
            return iterator
        } else {
            return None
        }
    }

    public func addSession(socket: _UdpSocket, eventHandler: SyslogServerEventHandlerIF, session: Object): Unit {
        synchronized(mtx) {
            var handlerMap = getHandlerMap(socket)

            if (handlerMap.isNone()) {
                handlerMap = HashMap()
            }

            handlerMap.getOrThrow().put(eventHandler, session)
        }
    }

    public func removeSocket(socket: _UdpSocket): Unit {
        synchronized(mtx) {
            var handlerMap = getHandlerMap(socket)

            if (handlerMap.isSome()) {
                handlerMap.getOrThrow().clear()
            }
        }
    }

    protected func getHandlerMap(socket: _UdpSocket): ?Map<SyslogServerEventHandlerIF, Object> {
        var handlerMap: ?Map<SyslogServerEventHandlerIF, Object> = None

        if (referHashMap.contains(socket)) {
            handlerMap = referHashMap.get(socket).getOrThrow()
        }

        return handlerMap
    }

    public func getSession(socket: _UdpSocket, eventHandler: SyslogServerEventHandlerIF): Object {
        synchronized(mtx) {
            var handlerMap = getHandlerMap(socket).getOrThrow()
            var session: Object = handlerMap.get(eventHandler).getOrThrow()

            return session
        }
    }
}

public class _UdpSocket <: Hashable & Equatable<_UdpSocket> {
    var socket: UdpSocket
    init(socket: UdpSocket) {
        this.socket = socket
    }

    public operator override func ==(other: _UdpSocket): Bool {
        if (this.socket.toString() == other.socket.toString()) {
            return true
        } else {
            return false
        }
    }

    //不知道具体的hashcode值如何计算
    public override func hashCode(): Int64 {
        return socket.localAddress.hashCode()
    }
}
