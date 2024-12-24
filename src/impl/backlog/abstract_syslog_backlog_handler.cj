package syslog4cj.impl.backlog

import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogUtility

public abstract class AbstractSyslogBackLogHandler <: SyslogBackLogHandlerIF {
    protected var appendReason = true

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
