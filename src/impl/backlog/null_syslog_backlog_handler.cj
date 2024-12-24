package syslog4cj.impl.backlog

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogBackLogHandlerIF

public class NullSyslogBackLogHandler <: SyslogBackLogHandlerIF {
    public static let INSTANCE = NullSyslogBackLogHandler()
    public func initialize(): Unit {}
    public func down(syslog: SyslogIF, reason: String): Unit {}
    public func up(syslog: SyslogIF): Unit {}
    public func log(syslog: SyslogIF, level: Int64, message: String, reason: String): Unit {}
}
