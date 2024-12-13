package syslog4cj

/**
 * SyslogMessageModifierIF 提供了一个所有Syslog4j 消息修改器实现的通用接口。
 */
public interface SyslogMessageModifierIF <: SyslogConstants {
    func modify(syslog: SyslogIF, facility: Int32, level: Int32, message: String): String

    func verify(message: String): Unit
}
