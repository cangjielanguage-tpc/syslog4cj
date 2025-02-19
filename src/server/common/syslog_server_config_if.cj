package syslog4cj.server.common

import std.reflect.ClassTypeInfo
import std.time.DateTimeFormat
import std.collection.ArrayList

/**
 * SyslogServerConfigIF 提供一个通用的、可扩展的配置接口，供所有实现 SyslogServerIF 的类使用,
 * 定义了与 Syslog 服务器的基本配置相关的操作，例如主机、端口、线程设置等。
 */
public interface SyslogServerConfigIF {

    // 仓颉中反射创建实例有问题，使用直接创建
    // /**
    //  * 获取 Syslog 服务器类的类型
    //  * @return Syslog 服务器类的类详细信息
    //  */
    // func getSyslogServerClass(): ClassTypeInfo

    /**
     * 创建 syslog server 实例
     * @return syslog server 实例
     */
    func createSyslogServer(): SyslogServerIF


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
