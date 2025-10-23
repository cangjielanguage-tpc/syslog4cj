package syslog4cj.impl.backlog

import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogUtility

/**
 * Syslog 积压日志处理的抽象基类\n
 * 提供默认的日志消息组合功能，将日志级别、主消息和原因信息合并为 Syslog 格式的字符串。
 */
public abstract class AbstractSyslogBackLogHandler <: SyslogBackLogHandlerIF {
    /**
     * 是否在日志消息末尾附加原因信息,默认值为true
     */
    protected var appendReason = true


    /**
     * 组合日志消息
     * 
     * @param syslog Syslog实例
     * @param level 日志级别
     * @param message主消息（ none 时转为 "UNKNOWN"）
     * @param reason原因信息（ none 时转为 "UNKNOWN"）
     * @return 格式化后的完整日志消息
     */
    protected func combine(syslog: SyslogIF, level: Int64, message: ?String, reason: ?String) {
        // Note: syslog is explicitly ignored by default

        let _message = message ?? "UNKNOWN"
        let _reason = reason ?? "UNKNOWN"

        var combinedMessage = SyslogUtility.getLevelString(level) + " " + _message

        if (this.appendReason) {
            combinedMessage += " [" + _reason + "]"
        }

        return combinedMessage
    }
}
