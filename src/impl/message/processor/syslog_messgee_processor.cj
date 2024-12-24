package syslog4cj.impl.message.processor

import syslog4cj.constants.SYSLOG_DATEFORMAT
import std.time.DateTime
import std.time.DateTimeFormat

public class SyslogMessageProcessor <: AbstractSyslogMessageProcessor {
    private static let INSTANCE = SyslogMessageProcessor()

    protected static var defaultInstance = INSTANCE

    public static func setDefault(messageProcessor: SyslogMessageProcessor) {
        defaultInstance = messageProcessor
    }

    public static func getDefault(): SyslogMessageProcessor {
        return defaultInstance
    }

    public func appendTimestamp(builder: StringBuilder, datetime: DateTime) {
        let datePrefix = datetime.toString(SYSLOG_DATEFORMAT)
        builder.append(datePrefix)
    }

    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String {
        let builder = StringBuilder()

        appendPriority(builder, facility, level)

        if (sendLocalTimestamp) {
            appendTimestamp(builder, DateTime.now())
        }

        if (sendLocalName) {
            appendLocalName(builder, localName)
        }

        return builder.toString()
    }

    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalName: Bool,
        datetime: DateTime): String {
        let builder = StringBuilder()

        appendPriority(builder, facility, level)
        appendTimestamp(builder, DateTime.now())

        if (sendLocalName) {
            appendLocalName(builder, localName)
        }

        return builder.toString()
    }
}
