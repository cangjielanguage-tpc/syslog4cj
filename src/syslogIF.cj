package syslog4cj

import std.time.DateTime

/**
 * SyslogIF 提供了一个公共接口，用于所有 Syslog4j 客户端实现。
 */
public interface SyslogIF <: SyslogConstants {
    func initialize(protocol: String, config: SyslogConfigIF): Unit

    func getProtocol(): String

    func getConfig(): SyslogConfigIF

    func backLog(level: Int32, message: String, reasonThrowable: Throwable): Unit

    func backLog(level: Int32, message: String, reason: String): Unit

    func log(level: Int32, message: String): Unit

    func log(level: Int32, message: String, datetime: DateTime): Unit

    func debug(message: String): Unit

    func info(message: String): Unit

    func notice(message: String): Unit

    func warn(message: String): Unit

    func error(message: String): Unit

    func critical(message: String): Unit

    func alert(message: String): Unit

    func emergency(message: String): Unit

    func log(level: Int32, message: SyslogMessageIF): Unit

    func log(level: Int32, message: SyslogMessageIF, datetime: DateTime): Unit

    func debug(message: SyslogMessageIF): Unit

    func info(message: SyslogMessageIF): Unit

    func notice(message: SyslogMessageIF): Unit

    func warn(message: SyslogMessageIF): Unit

    func error(message: SyslogMessageIF): Unit

    func critical(message: SyslogMessageIF): Unit

    func alert(message: SyslogMessageIF): Unit

    func emergency(message: SyslogMessageIF): Unit

    func flush(): Unit

    func shutdown(): Unit

    func setMessageProcessor(messageProcessor: SyslogMessageProcessorIF): Unit

    func getMessageProcessor(): SyslogMessageProcessorIF

    func setStructuredMessageProcessor(messageProcessor: SyslogMessageProcessorIF): Unit

    func getStructuredMessageProcessor(): SyslogMessageProcessorIF
}
