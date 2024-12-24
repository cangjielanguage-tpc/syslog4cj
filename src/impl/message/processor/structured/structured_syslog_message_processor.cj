package syslog4cj.impl.message.processor.structured

import syslog4cj.impl.message.processor.AbstractSyslogMessageProcessor
import syslog4cj.impl.message.processor.SyslogMessageProcessor
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import syslog4cj.constants.STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE
import syslog4cj.constants.STRUCTURED_DATA_PROCESS_ID_DEFAULT_VALUE
import syslog4cj.constants.SYSLOG_DATEFORMAT_STRUCTURED
import std.time.DateTime
import std.time.DateTimeFormat

public class StructuredSyslogMessageProcessor <: AbstractSyslogMessageProcessor {
    public static let VERSION = "1"

    private static let INSTANCE = StructuredSyslogMessageProcessor()

    protected static var defaultInstance = INSTANCE

    private var applicationName = STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE
    private var processId = STRUCTURED_DATA_PROCESS_ID_DEFAULT_VALUE
    private var dateTimeFormat = DateTimeFormat.of(SYSLOG_DATEFORMAT_STRUCTURED)

    public static func setDefault(messageProcessor: StructuredSyslogMessageProcessor) {
        defaultInstance = messageProcessor
    }
    public static func getDefault() {
        return defaultInstance
    }

    public init() {
        super()
    }

    public init(applicationName: String) {
        super()
        this.applicationName = applicationName
    }

    public func getDateTimeFormatter() {
        return dateTimeFormat
    }

    public func setDateTimeFormatter(dateTimeFormatter: DateTimeFormat) {
        this.dateTimeFormat = dateTimeFormatter
    }

    public func getApplicationName() {
        return this.applicationName
    }

    public func setApplicationName(applicationName: String) {
        this.applicationName = applicationName
    }

    public func getProcessId() {
        return this.processId
    }

    public func setProcessId(processId: String) {
        this.processId = processId
    }

    public func appendTimestamp(builder: StringBuilder, datetime: DateTime) {
        builder.append(datetime.toString(this.dateTimeFormat))
        builder.append(' ')
    }

    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String {
        return createSyslogHeaderInner(facility, level, localName, DateTime.now())
    }

    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalName: Bool,
        datetime: DateTime): String {
        return createSyslogHeaderInner(facility, level, localName, datetime)
    }

    private func createSyslogHeaderInner(facility: Int64, level: Int64, localName: ?String, datetime: DateTime): String {
        let builder = StringBuilder()
        appendPriority(builder, facility, level)
        builder.append(VERSION)
        builder.append(' ')
        appendTimestamp(builder, datetime)
        appendLocalName(builder, localName)
        builder.append(StructuredSyslogMessage.nilProtect(this.applicationName))
        builder.append(' ')
        builder.append(StructuredSyslogMessage.nilProtect(this.processId))
        builder.append(' ')
        return builder.toString()
    }
}
