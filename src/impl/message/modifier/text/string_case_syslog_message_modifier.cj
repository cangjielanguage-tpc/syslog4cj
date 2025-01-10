package syslog4cj.impl.message.modifier.text

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogRuntimeException

public class StringCaseSyslogMessageModifier <: SyslogMessageModifierIF {
    public static let LOWER_CASE: UInt8 = 0
    public static let UPPER_CASE: UInt8 = 1

    public static let LOWER:StringCaseSyslogMessageModifier = StringCaseSyslogMessageModifier(LOWER_CASE)
    public static let UPPER:StringCaseSyslogMessageModifier = StringCaseSyslogMessageModifier(UPPER_CASE)

    protected var stringCase = LOWER_CASE

    public StringCaseSyslogMessageModifier(stringCase: UInt8) {
        this.stringCase = stringCase

        if (stringCase < LOWER_CASE || stringCase > UPPER_CASE) {
            throw SyslogRuntimeException("stringCase must be LOWER_CASE (0) or UPPER_CASE (1)")
        }
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        var _message = message

        if (!message.isEmpty()) {
            if (this.stringCase == LOWER_CASE) {
                _message = _message.toAsciiLower()

            } else if (this.stringCase == UPPER_CASE) {
                _message = _message.toAsciiUpper()
            }
        }

        return _message
    }

    public func verify(message: String): Bool {
        return true
    }
}
