package syslog4cj.impl.message.modifier.text

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF

public class PrefixSyslogMessageModifier <: SyslogMessageModifierIF {
    protected var prefix = ""
    protected var delimiter = " "

    public init() {
        //
    }

    public init(prefix: String) {
        this.prefix = prefix
    }

    public init(prefix: String, delimiter: String) {
        this.prefix = prefix
        if (!delimiter.isEmpty()) {
            this.delimiter = delimiter
        }
    }

    public func getPrefix() {
        return this.prefix
    }

    public func setPrefix(prefix: String) {
        this.prefix = prefix
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        if (this.prefix.trimAscii().isEmpty()) {
            return message
        }
        return this.prefix + this.delimiter + message
    }

    public func verify(message: String): Bool {
        return true
    }
}
