package syslog4cj.common

/**
 * SyslogMessageModifierIF 提供了一个所有Syslog4j 消息修改器实现的通用接口。
 */
public interface SyslogMessageModifierIF {

    /**
     * 修改Syslog消息
     * @param syslog Syslog实例
     * @param facility facility值
     * @param level 日志级别值
     * @param message 消息内容
     * @return 修改后的消息内容
     */
    func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String

    /**
     * 验证消息内容
     * @param message 消息内容
     * @return 是否有效
     */
    func verify(message: String): Bool
}
