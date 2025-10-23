package syslog4cj.impl.backlog

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogBackLogHandlerIF

/**
 * 空实现的 Syslog 积压日志处理器（空对象模式）\n
 * 所有方法均为空实现，用于禁用积压日志处理功能。
 */
public class NullSyslogBackLogHandler <: SyslogBackLogHandlerIF {
    /**单例实例*/
    public static let INSTANCE = NullSyslogBackLogHandler()

    /**空初始化方法*/
    public func initialize(): Unit {}
    /**空关闭方法*/
    public func down(syslog: SyslogIF, reason: String): Unit {}
    /**空启动方法*/
    public func up(syslog: SyslogIF): Unit {}
    /**空日志记录方法（不执行任何操作）*/
    public func log(syslog: SyslogIF, level: Int64, message: String, reason: String): Unit {}
}
