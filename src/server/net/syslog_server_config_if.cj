package syslog4cj.server.net

import std.reflect.ClassTypeInfo
import std.time.DateTime
import std.net.SocketAddress
import std.collection.ArrayList
import std.time.DateTimeFormat

/**
 * SyslogServerConfigIF 提供一个通用的、可扩展的配置接口，供所有实现 SyslogServerIF 的类使用,
 * 定义了与 Syslog 服务器的基本配置相关的操作，例如主机、端口、线程设置等。
 */
public interface SyslogServerConfigIF {
    /**
     * 获取 Syslog 服务器类的类型
     * @return Syslog 服务器类的类详细信息
     */
    func getSyslogServerClass(): ClassTypeInfo

    /**
     * 获取服务器的主机名或 IP 地址。
     * @return 主机名或 IP 地址
     */
    func getHost(): String

    /**
     * 设置服务器的主机名或 IP 地址。
     * @param host 服务器的主机名或 IP 地址
     */
    func setHost(host: String): Unit

    /**
     * 获取服务器的端口号。
     * @return 服务器的端口号
     */
    func getPort(): UInt16

    /**
     * 设置服务器的端口号。
     * @param port 服务器的端口号
     */
    func setPort(port: UInt16): Unit

    ////关于是否使用守护线程，仓颉的线程部分未看到守护线程相关内容
    //func isUseDaemonThread(): Bool
    //func setUseDaemonThread(useDaemonThread: Bool): Unit

    /**
     * 获取服务器线程的优先级。
     * @return 服务器线程的优先级
     */
    func getThreadPriority(): Int64

    /**
     * 设置服务器线程的优先级。
     * @param threadPriority 服务器线程的优先级
     */
    func setThreadPriority(threadPriority: Int64): Unit

    /**
     * 获取事件处理器列表。
     * @return 事件处理器列表
     */
    func getEventHandlers(): ArrayList<SyslogServerEventHandlerIF>

    /**
     * 获取服务器关闭时等待的时间（毫秒）。
     * @return 关闭时等待的时间（毫秒）
     */
    func getShutdownWait(): Int64

    /**
     * 设置服务器关闭时等待的时间（毫秒）。
     * @param shutdownWait 关闭时等待的时间（毫秒）
     */
    func setShutdownWait(shutdownWait: Int64): Unit

    /**
     * 向事件处理器列表添加一个事件处理器。
     * @param eventHandler 要添加的事件处理器
     */
    func addEventHandler(eventHandler: SyslogServerEventHandlerIF): Unit

    /**
     * 在指定位置插入事件处理器。
     * @param pos 插入位置
     * @param eventHandler 要插入的事件处理器
     */
    func insertEventHandler(pos: Int64, eventHandler: SyslogServerEventHandlerIF): Unit

    /**
     * 从事件处理器列表中移除指定的事件处理器。
     * @param eventHandler 要移除的事件处理器
     */
    func removeEventHandler(eventHandler: SyslogServerEventHandlerIF): Unit

    /**
     * 移除所有的事件处理器。
     */
    func removeAllEventHandlers(): Unit

    /**
     * 判断是否使用结构化数据（例如 RFC 5424 中的结构化数据）。
     * @return 如果使用结构化数据，返回 true；否则返回 false
     */
    func isUseStructuredData(): Bool

    /**
     * 设置是否使用结构化数据（例如 RFC 5424 中的结构化数据）。
     * @param useStructuredData 如果为 true，使用结构化数据；否则不使用
     */
    func setUseStructuredData(useStructuredData: Bool): Unit

    /**
     * 获取日期时间格式化器对象，用于格式化日志的时间戳。
     * @return 日期时间格式化器对象
     */
    func getDateTimeFormatter(): ?DateTimeFormat

    /**
     * 设置日期时间格式化器，用于格式化日志的时间戳。
     * @param dateTimeFormatter 日期时间格式化器对象
     */
    func setDateTimeFormatter(dateTimeFormatter: DateTimeFormat): Unit
}

/**
 * SyslogServerEventHandlerIF 提供 syslog 服务器事件处理器，提供用于处理 Syslog 服务器事件的接口。
 */
public interface SyslogServerEventHandlerIF <: Hashable & Equatable<SyslogServerEventHandlerIF> {
    func initialize(syslogServer: SyslogServerIF): Unit

    func destroy(syslogServer: SyslogServerIF): Unit
}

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
    func sessionOpened(syslogServer: SyslogServerIF, socketAddress: ?SocketAddress): ?Object

    func event(session: Object, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, event: SyslogServerEventIF): Unit

    func exception(session: ?Object, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, exception: Exception): Unit

    func sessionClosed(session: Object, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, timeout: Bool): Unit
}

/**
 * SyslogServerSessionlessEventHandlerIF 接口为 Syslog4j 服务器事件处理程序提供了扩展接口。
 * <p>该接口专门用于处理没有会话状态的 Syslog 事件。这意味着它不依赖于会话的生命周期，而是更专注于单次事件的处理。</p>
 * <p>与会话事件处理不同，该接口适用于不需要保存会话状态的场景，例如处理临时或无状态的 Syslog 消息。</p>
 */
public interface SyslogServerSessionlessEventHandlerIF <: SyslogServerEventHandlerIF {
    func event(syslogServer: SyslogServerIF, socketAddress: SocketAddress, event: SyslogServerEventIF): Unit

    func exception(syslogServer: SyslogServerIF, socketAddress: SocketAddress, exception: Exception): Unit
}
