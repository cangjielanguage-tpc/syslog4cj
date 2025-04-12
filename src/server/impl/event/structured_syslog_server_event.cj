package syslog4cj.server.impl.event

import syslog4cj.constants.*
import std.time.DateTime
import std.time.DateTimeFormat
import std.net.SocketAddress
import std.time.TimeZone
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import std.net.IPAddress

public class StructuredSyslogServerEvent <: SyslogServerEvent {
    protected var applicationName: String = STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE
    protected var processId = String.empty
    protected var dateTimeFormatter: ?DateTimeFormat = None

    public init(message: Array<Byte>, length: Int64, inetAddress: IPAddress) {
        super()
        initialize(message, length, inetAddress, None)
        parse()
    }

    public init(message: Array<Byte>, length: Int64, inetAddres: IPAddress, sysLogServerTimeZone: TimeZone) {
        super()
        initialize(message, length, inetAddres, sysLogServerTimeZone)
        parse()
    }

    public init(message: String, inetAddress: IPAddress) {
        super()
        initialize(message, inetAddress, None)
        parse()
    }
    
    public StructuredSyslogServerEvent(message: String, inetAddress: IPAddress, sysLogServerTimeZone: TimeZone) {
        super()
        initialize(message, inetAddress, sysLogServerTimeZone)
        parse()
    }

    public func getDateTimeFormatter(): DateTimeFormat {
        if (dateTimeFormatter.isNone()) {
            this.dateTimeFormatter = DateTimeFormat.of(SYSLOG_DATEFORMAT_STRUCTURED)
        }

        return dateTimeFormatter.getOrThrow()
    }

    public func setDateTimeFormatter(dateTimeFormatter: String) {
        this.dateTimeFormatter = DateTimeFormat.of(dateTimeFormatter)
    }

    protected func parseApplicationName() {
        var i = this.message.indexOf(' ')

        if (i.isSome()) {
            var rel_i = i.getOrThrow()
            this.applicationName = this.message[0..rel_i].trimAscii()
            this.message = this.message[rel_i + 1..message.size]
            parseProcessId()
        }

        if (STRUCTURED_DATA_NILVALUE == this.applicationName) {
            this.applicationName = String.empty
        }
    }

    protected func parseProcessId() {
        var i = this.message.indexOf(' ')

        if (i.isSome()) {
            var rel_i = i.getOrThrow()
            this.processId = this.message[0..rel_i].trimAscii()
            this.message = this.message[rel_i + 1..message.size]
        }

        if (STRUCTURED_DATA_NILVALUE == this.processId) {
            this.processId = ""
        }
    }

    protected func parseDate() {
        // skip VERSION field
        var i = this.message.indexOf(' ')
        this.message = this.message[i.getOrThrow() + 1..]

        // parse the date
        i = this.message.indexOf(' ')

        if (i.isSome()) {
            var rel_i = i.getOrThrow()
            var dateString = this.message[0..rel_i].trimAscii()
            try {
                var formatter = getDateTimeFormatter().format
                if (!hasTimeZone(dateString) && sysLogServerTimeZone.isSome()) {
                    formatter = formatter + sysLogServerTimeZone.getOrThrow().id
                }
                this.date = DateTime.parse(dateString, formatter)
                this.message = this.message[dateString.size + 1..]
            } catch (e: Exception) {
                e.printStackTrace()
                super.parseDate()
            }
        }
    }

    protected func parseHost(): Unit {
        var i = this.message.indexOf(' ')
        
        if (i.isSome()) {
            var rel_i = i.getOrThrow()
            this.host = this.message[0..rel_i].trimAscii()
            this.message = this.message[rel_i + 1..message.size]
            parseApplicationName()
        }
    }

    public func getApplicationName(): String {
        return this.applicationName
    }

    public func getProcessId(): String {
        return this.processId
    }

    public func getStructuredMessage(): StructuredSyslogMessage {
        try {
            return StructuredSyslogMessage.fromString(getMessage())
        } catch (e: IllegalArgumentException) {
            return StructuredSyslogMessage(String.empty, String.empty, None, getMessage())
        }
    }
}
