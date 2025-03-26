package syslog4cj.impl.message.modifier.text

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF

public class SuffixSyslogMessageModifier <: SyslogMessageModifierIF {
    protected var suffix = ""
    protected var delimiter = " "

    public init() {
        //
    }

    public init(suffix: String) {
        this.suffix = suffix
    }

    public init(suffix: String, delimiter: String) {
        this.suffix = suffix
        if (!delimiter.isEmpty()) {
            this.delimiter = delimiter
        }
    }

    public func getSuffix() {
        return this.suffix
    }

    public func setSuffix(suffix: String) {
        this.suffix = suffix
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        if (this.suffix.trimAscii().isEmpty()) {
            return message
        }

        return message + this.delimiter + this.suffix
    }

    public func verify(message: String): Bool {
        return true
    }
}
