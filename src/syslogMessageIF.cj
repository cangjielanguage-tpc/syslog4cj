package syslog4cj

/**
 * SyslogMessageIF 提供了所有 Syslog4j 事件实现的通用接口。
 */
public interface SyslogMessageIF {
    func createMessage(): String
}
