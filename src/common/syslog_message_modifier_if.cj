package syslog4cj.common

/**
 * SyslogMessageModifierIF 提供了一个所有Syslog4j 消息修改器实现的通用接口。
 */
public interface SyslogMessageModifierIF  {
    func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String

    func verify(message: String): Unit
}
