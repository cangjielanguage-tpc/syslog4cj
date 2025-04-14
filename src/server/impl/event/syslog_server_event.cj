package syslog4cj.server.impl.event

import syslog4cj.server.common.SyslogServerEventIF
import std.time.DateTime
import std.time.TimeZone
import std.net.IPAddress
import std.collection.concurrent.NonBlockingQueue
import std.unittest.TimeNow
import std.time.DateTimeFormat
import std.regex.Matcher
import std.regex.Regex
import std.convert.Parsable

/**
 * SyslogServerEvent 提供了 SyslogServerEventIF 接口的实现。
 */
public open class SyslogServerEvent <: SyslogServerEventIF {
    public static let DATE_FORMAT = "MMM dd HH:mm:ss yyyy"
    public static let DATE_FORMAT_S = "MMM d HH:mm:ss yyyy"

    protected var charSet: String = "UTF-8"
    protected var rawString: String = String.empty
    protected var rawBytes: Array<Byte> = Array<Byte>()
    protected var rawLength: Int64 = -1
    protected var date: ?DateTime = None
    protected var level: Int64 = -1
    protected var facility: Int64 = -1
    protected var host: String = String.empty
    protected var _isHostStrippedFromMessage: Bool = false
    protected var message: String = String.empty

    protected var socketAddress: ?IPAddress = None

    protected var sysLogServerTimeZone: ?TimeZone = None

    protected SyslogServerEvent() {
    }

    public static func createSyslogServerEvent(message: String, socketAddress: IPAddress): SyslogServerEvent {
        let temp_SyslogServerEvent = SyslogServerEvent()
        temp_SyslogServerEvent.rawString = message
        temp_SyslogServerEvent.rawLength = message.size
        temp_SyslogServerEvent.socketAddress = socketAddress
        temp_SyslogServerEvent.message = message
        temp_SyslogServerEvent.parse()
        return temp_SyslogServerEvent
    }

    public static func createSyslogServerEvent(message: String, socketAddress: IPAddress, sysLogServerTimeZone: TimeZone): SyslogServerEvent {
        let temp_SyslogServerEvent = SyslogServerEvent()
        temp_SyslogServerEvent.rawString = message
        temp_SyslogServerEvent.rawLength = message.size
        temp_SyslogServerEvent.socketAddress = socketAddress
        temp_SyslogServerEvent.message = message
        temp_SyslogServerEvent.sysLogServerTimeZone = sysLogServerTimeZone
        temp_SyslogServerEvent.parse()
        return temp_SyslogServerEvent
    }

    public static func createSyslogServerEvent(message: Array<Byte>, length: Int64, socketAddress: IPAddress): SyslogServerEvent {
        let temp_SyslogServerEvent = SyslogServerEvent()
        temp_SyslogServerEvent.rawBytes = message
        temp_SyslogServerEvent.rawLength = length
        temp_SyslogServerEvent.socketAddress = socketAddress
        temp_SyslogServerEvent.parse()
        return temp_SyslogServerEvent
    }

    public static func createSyslogServerEvent(message: Array<Byte>, length: Int64, socketAddress: IPAddress,
        sysLogServerTimeZone: TimeZone): SyslogServerEvent {
        let temp_SyslogServerEvent = SyslogServerEvent()
        temp_SyslogServerEvent.rawBytes = message
        temp_SyslogServerEvent.rawLength = length
        temp_SyslogServerEvent.socketAddress = socketAddress
        temp_SyslogServerEvent.sysLogServerTimeZone = sysLogServerTimeZone
        temp_SyslogServerEvent.parse()
        return temp_SyslogServerEvent
    }

    protected func initialize(message: String, socketAddress: IPAddress, sysLogServerTimeZone: ?TimeZone): Unit {
        this.rawString = message
        this.rawLength = message.size
        this.socketAddress = socketAddress
        this.message = message
        this.sysLogServerTimeZone = sysLogServerTimeZone
    }

    protected func initialize(message: Array<Byte>, length: Int64, socketAddress: IPAddress,
        sysLogServerTimeZone: ?TimeZone): Unit {
        this.rawBytes = message
        this.rawLength = length
        this.socketAddress = socketAddress
        this.sysLogServerTimeZone = sysLogServerTimeZone
    }

    protected open func parseHost(): Unit {
        var i: ?Int64 = this.message.indexOf(" ")

        if (i.isSome()) {
            this.host = this.message[0..i.getOrThrow()].trimAscii()
        }
    }

    protected open func parseDate(): Unit {
        var datelength = 16
        var dateFormatS: String = DATE_FORMAT
        var isDate8601: Bool = false

        if (this.message.size > datelength) {
            if (this.message[5] == b' ') {
                datelength = 15
                dateFormatS = DATE_FORMAT_S
            }

            if (this.message[0].isAsciiNumber()) {
                datelength = this.message.indexOf(" ").getOrThrow() + 1
                isDate8601 = true
            }

            var originalDate: String = this.message[0..datelength - 1]

            try {
                if (!isDate8601) {
                    this.date = parseDateBasedOnFormat(originalDate, datelength, dateFormatS)
                } else {
                    this.date = parse8601Date(originalDate)
                }

                this.message = this.message[datelength..]
            } catch (e: Exception) {
                this.date = DateTime.nowUTC()
            }
        }

        parseHost()
    }

    private func parseDateBasedOnFormat(originalDate: String, dateLength: Int64, format: String): DateTime {
        var year: String = DateTime.now().year.toString()
        var modifiedDate: String = originalDate + " " + year
        var dateFormat: DateTimeFormat = DateTimeFormat.of(format)

        if (sysLogServerTimeZone.isSome()) {
            modifiedDate = modifiedDate + " " + sysLogServerTimeZone.getOrThrow().toString()
            dateFormat = DateTimeFormat.of(format + " zzzz")
        }

        return DateTime.parse(modifiedDate, dateFormat)
    }

    private func parse8601Date(date: String): DateTime {
        if (!hasTimeZone(date) && sysLogServerTimeZone.isSome()) {
            return DateTime.parse(date + " " + sysLogServerTimeZone.getOrThrow().toString())
        }

        return DateTime.parse(date)
    }

    protected func hasTimeZone(date: String): Bool {
        var ini_size = date.size
        var mather: Matcher = Matcher(Regex(".*[Z+-].*"), date[ini_size - 6..ini_size])
        return mather.allCount() != 0
    }

    protected func parse(): Unit {
        if (this.message.isEmpty()) {
            this.message = String.fromUtf8(this.rawBytes[0..rawLength])
        }

        if (this.message[0] == b'<') {
            match (this.message.indexOf('>')) {
                case Some(i) where i <= 4 =>
                    let priorityStr = this.message[1..i]
                    var priority: Int64 = 0
                    try {
                        priority = Int64.tryParse(priorityStr).getOrThrow()
                        this.facility = priority & (-1 << 3)	
                        this.level = priority - this.facility
                        this.message = this.message[i + 1..message.size]
                        parseDate()
                    } catch (e: NoneValueException) {
                        //
                    }
                    parseHost()
                case _ => ()
            }
        }
    }

    public func getFacility(): Int64 {
        return this.facility
    }

    public func setFacility(facility: Int64): Unit {
        this.facility = facility
    }

    public func getRaw(): Array<Byte> {
        if (!this.rawString.isEmpty()) {
            return rawString.toArray()
        } else if (this.rawBytes.size == this.rawLength) {
            return this.rawBytes
        } else {
            var newRawBytes: Array<Byte> = Array<Byte>(this.rawLength, repeat: 0)
            this.rawBytes.copyTo(newRawBytes, 0, 0, this.rawLength)
            return newRawBytes;
        }
    }

    protected func getDefaultServerZoneId(): String {
        if (sysLogServerTimeZone.isNone()) {
            return TimeZone.UTC.id
        }
        return sysLogServerTimeZone.getOrThrow().id
    }

    public func getRawLength(): Int64 {
        return this.rawLength;
    }

    public func getDate(): ?DateTime {
        return this.date;
    }

    public func setDate(date: DateTime): Unit {
        this.date = date
    }

    public func getLevel(): Int64 {
        return this.level;
    }

    public func setLevel(level: Int64): Unit {
        this.level = level
    }

    public func getHost(): String {
        return this.host
    }

    public func setHost(host: String): Unit {
        this.host = host
    }

    public func isHostStrippedFromMessage(): Bool {
        return _isHostStrippedFromMessage
    }

    public func getMessage(): String {
        return this.message
    }

    public func setMessage(message: String): Unit {
        this.message = message
    }
}
