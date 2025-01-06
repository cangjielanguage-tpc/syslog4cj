package syslog4cj.impl.message.modifier.escape

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF

public class HTMLEntityEscapeSyslogMessageModifier <: SyslogMessageModifierIF {
    public static func createDefault(): SyslogMessageModifierIF {
        return HTMLEntityEscapeSyslogMessageModifier()
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        if (!message.isEmpty() && !message.trimAscii().isEmpty()) {
            var escapedMessage: String = escapeHtml(message)
            return escapedMessage
        }
        return message
    }

    public override func verify(message: String): Bool {
        return true
    }

    public static func escapeHtml(message: String): String {
        var b = StringBuilder(message.size)
        for (ch in message.toRuneArray()) {
            if (ch == r'<') {
                b.append("&lt;")
            } else if (ch == r'>') {
                b.append("&gt;")
            } else if (ch == r'"') {
                b.append("&quot;")
            } else if (ch == r'\'') {
                b.append("&#39;")
            } else if (ch == r'&') {
                b.append("&amp;")
            } else if (ch >= r' ' && ch <= r'~') {
                b.append(ch)
            } else if (ch.isAsciiWhiteSpace()) {
                b.append("&#")
                b.append(UInt32(ch))
                b.append(";")
            } else if (ch.isAsciiControl()) {
                
            } else {
                b.append("&#")
                b.append(UInt32(ch))
                b.append(";")
            }
        }
        return b.toString()
    }

}
