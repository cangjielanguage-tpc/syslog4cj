package syslog4cj.server.common

import std.time.DateTime
import std.time.DateTimeFormat
import std.net.SocketAddress
import std.collection.HashMap

/**
 * SyslogServerEventIF 定义了处理 Syslog 服务器事件时所需的基本方法，用于获取事件的原始数据、事件的设施代码和接收事件的日期等信息。
 */
public interface SyslogServerEventIF {
    /**
     * Note: getRaw() may use System.arraycopy(..) each time it is called; best to call it once and store the result.
     *
     * @return Returns the raw data received from the client.
     */
    func getRaw(): Array<Byte>

    func getFacility(): Int64

    func setFacility(facility: Int64): Unit

    func getDate(): ?DateTime

    func setDate(date: DateTime): Unit

    func getLevel(): Int64

    func setLevel(level: Int64): Unit

    func getHost(): String

    func setHost(host: String): Unit

    func isHostStrippedFromMessage(): Bool

    func getMessage(): String

    func setMessage(message: String): Unit
}

/**
 * SyslogServerSessionEventHandlerIF 接口定义了处理 Syslog 服务器会话事件的回调方法。
 * 该接口继承自 SyslogServerEventHandlerIF，并增加了会话级别的事件处理方法。
 * 通过实现该接口，可以处理与特定会话相关的事件，例如会话的打开、关闭、异常发生等。
 * 此接口适用于那些希望在会话级别上响应 Syslog 事件（如客户端连接、数据处理和连接关闭）的应用程序。
 */
public interface SyslogServerSessionEventHandlerIF <: SyslogServerEventHandlerIF {
    func sessionOpened(session: Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress): Unit

    func event(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, event: SyslogServerEventIF): Unit

    func exception(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, exception: Exception): Unit

    func sessionClosed(session: Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, timeout: Bool): Unit
}

/**
 * SyslogServerSessionlessEventHandlerIF 接口为 Syslog4j 服务器事件处理程序提供了扩展接口。
 * <p>该接口专门用于处理没有会话状态的 Syslog 事件。这意味着它不依赖于会话的生命周期，而是更专注于单次事件的处理。</p>
 * <p>与会话事件处理不同，该接口适用于不需要保存会话状态的场景，例如处理临时或无状态的 Syslog 消息。</p>
 */
public interface SyslogServerSessionlessEventHandlerIF <: SyslogServerEventHandlerIF {
    func event(syslogServer: SyslogServerIF, socketAddress: SocketAddress, event: SyslogServerEventIF): Unit

    func exception(syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, exception: Exception): Unit
}

/**
 * SyslogServerEventHandlerIF 提供 syslog 服务器事件处理器，提供用于处理 Syslog 服务器事件的接口。
 */
public interface SyslogServerEventHandlerIF {
    func initialize(syslogServer: SyslogServerIF): Unit

    func destroy(syslogServer: SyslogServerIF): Unit
}

public class Session {
    private let attributes = HashMap<String, Object>()

    public func setAttribute(name: String, value: Object): Unit {
        attributes.put(name, value)
    }

    public func getAttribute(name: String): ?Object {
        return attributes.get(name)
    }

    public func removeAttribute(name: String): ?Object {
        return attributes.remove(name)
    }
}