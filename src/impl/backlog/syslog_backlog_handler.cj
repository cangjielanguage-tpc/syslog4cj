package syslog4cj.impl.backlog

import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.LEVEL_WARN

public class SyslogBackLogHandler <: AbstractSyslogBackLogHandler {
    protected let syslog: SyslogIF
    protected let downLevel = LEVEL_WARN
    protected let upLevel = LEVEL_WARN

    public init(syslog: SyslogIF) {
        this.syslog = syslog
    }

    public init(syslog: SyslogIF, appendReason: Bool) {
        this.syslog = syslog
        this.appendReason = appendReason
    }

    public func initialize() {
        //
    }

    public func log(syslog: SyslogIF, level: Int64, message: String, reason: String): Unit {
        if (this.syslog.getProtocol() == syslog.getProtocol()) {
            throw SyslogRuntimeException(
                'Ignoring this log entry since the backLog protocol "${this.syslog.getProtocol()}" is the same as the main protocol'
            )
        }
        let combinedMessage = combine(syslog, level, message, reason)
        this.syslog.log(level, combinedMessage)
    }

    public func down(syslog: SyslogIF, reason: String): Unit {
        if (this.syslog.getProtocol() != syslog.getProtocol()) {
            this.syslog.log(this.downLevel, "Syslog protocol \"" + syslog.getProtocol() + "\" is down: " + reason)
        }
    }

    public func up(syslog: SyslogIF): Unit {
        if (this.syslog.getProtocol() != syslog.getProtocol()) {
            this.syslog.log(this.downLevel, "Syslog protocol \"" + syslog.getProtocol() + "\" is up")
        }
    }
}
