package syslog4cj.common

import std.time.DateTime

/**
 * SyslogIF 提供了一个公共接口，用于所有 Syslog4j 客户端实现。
 */
public interface SyslogIF {
    /**
     * 初始化Syslog实例
     * @param protocol 协议名称
     * @param config 配置对象
     */
    func initialize(protocol: String, config: SyslogConfigIF): Unit

    /**
     * 获取协议名称
     * @return 协议名称
     */
    func getProtocol(): String

    /**
     * 获取配置对象
     * @return 配置对象
     */
    func getConfig(): SyslogConfigIF

    /**
     * 记录日志
     * @param level 日志级别值
     * @param message 消息内容
     * @param reasonThrowable 异常对象
     */
    func backLog(level: Int64, message: String, reasonThrowable: Exception): Unit

    /**
     * 记录日志
     * @param level 日志级别值
     * @param message 消息内容
     * @param reason 原因
     */
    func backLog(level: Int64, message: String, reason: String): Unit

    /**
     * 记录日志
     * @param level 日志级别值
     * @param message 消息内容
     */
    func log(level: Int64, message: String): Unit

    /**
     * 记录日志
     * @param level 日志级别值
     * @param message 消息内容
     * @param datetime 日期时间
     */
    func log(level: Int64, message: String, datetime: DateTime): Unit

    /**
     * 记录调试日志
     * @param message 消息内容
     */
    func debug(message: String): Unit

    /**
     * 记录信息日志
     * @param message 消息内容
     */
    func info(message: String): Unit

    /**
     * 记录通知日志
     * @param message 消息内容
     */
    func notice(message: String): Unit

    /**
     * 记录警告日志
     * @param message 消息内容
     */
    func warn(message: String): Unit

    /**
     * 记录错误日志
     * @param message 消息内容
     */
    func error(message: String): Unit

    /**
     * 记录严重错误日志
     * @param message 消息内容
     */
    func critical(message: String): Unit

    /**
     * 记录警报日志
     * @param message 消息内容
     */
    func alert(message: String): Unit

    /**
     * 记录紧急日志
     * @param message 消息内容
     */
    func emergency(message: String): Unit

    /**
     * 记录日志
     * @param level 日志级别值
     * @param message 消息对象
     */
    func log(level: Int64, message: SyslogMessageIF): Unit

    /**
     * 记录日志
     * @param level 日志级别值
     * @param message 消息对象
     * @param datetime 日期时间
     */
    func log(level: Int64, message: SyslogMessageIF, datetime: DateTime): Unit

    /**
     * 记录调试日志
     * @param message 消息对象
     */
    func debug(message: SyslogMessageIF): Unit

    /**
     * 记录信息日志
     * @param message 消息对象
     */
    func info(message: SyslogMessageIF): Unit

    /**
     * 记录通知日志
     * @param message 消息对象
     */
    func notice(message: SyslogMessageIF): Unit

    /**
     * 记录警告日志
     * @param message 消息对象
     */
    func warn(message: SyslogMessageIF): Unit

    /**
     * 记录错误日志
     * @param message 消息对象
     */
    func error(message: SyslogMessageIF): Unit

    /**
     * 记录严重错误日志
     * @param message 消息对象
     */
    func critical(message: SyslogMessageIF): Unit

    /**
     * 记录警报日志
     * @param message 消息对象
     */
    func alert(message: SyslogMessageIF): Unit

    /**
     * 记录紧急日志
     * @param message 消息对象
     */
    func emergency(message: SyslogMessageIF): Unit

    /**
     * 刷新日志
     */
    func flush(): Unit

    /**
     * 关闭Syslog实例
     */
    func shutdown(): Unit

    /**
     * 设置消息处理器
     * @param messageProcessor 消息处理器
     */
    func setMessageProcessor(messageProcessor: SyslogMessageProcessorIF): Unit

    /**
     * 获取消息处理器
     * @return 消息处理器
     */
    func getMessageProcessor(): SyslogMessageProcessorIF

    /**
     * 设置结构化消息处理器
     * @param messageProcessor 消息处理器
     */
    func setStructuredMessageProcessor(messageProcessor: SyslogMessageProcessorIF): Unit

    /**
     * 获取结构化消息处理器
     * @return 消息处理器
     */
    func getStructuredMessageProcessor(): SyslogMessageProcessorIF
}
