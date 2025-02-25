package syslog4cj.server.impl.event

import syslog4cj.server.common.SyslogServerEventIF
import std.time.DateTime
import std.time.TimeZone
import std.net.SocketAddress
import std.collection.concurrent.NonBlockingQueue
import std.unittest.TimeNow
import std.unicode.UnicodeExtension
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

    protected var socketAddress: ?SocketAddress = None

    protected var sysLogServerTimeZone: ?TimeZone = None

    protected SyslogServerEvent() {
    }

    public init(message: String, socketAddress: SocketAddress) {
        this.rawString = message
        this.rawLength = message.size
        this.socketAddress = socketAddress
        this.message = message
        // parse()
    }

    public init(message: String, socketAddress: SocketAddress, sysLogServerTimeZone: TimeZone) {
        this.rawString = message
        this.rawLength = message.size
        this.socketAddress = socketAddress
        this.message = message
        this.sysLogServerTimeZone = sysLogServerTimeZone
        //parse()
    }

    public init(message: Array<Byte>, length: Int64, socketAddress: SocketAddress) {
        this.rawBytes = message
        this.rawLength = length
        this.socketAddress = socketAddress
        //parse()
    }

    public init(message: Array<Byte>, length: Int64, socketAddress: SocketAddress, sysLogServerTimeZone: TimeZone) {
        this.rawBytes = message
        this.rawLength = length
        this.socketAddress = socketAddress
        this.sysLogServerTimeZone = sysLogServerTimeZone
        //parse()
    }

    protected func initialize(message: String, socketAddress: SocketAddress, sysLogServerTimeZone: ?TimeZone): Unit {
        this.rawString = message
        this.rawLength = message.size
        this.socketAddress = socketAddress
        this.message = message
        this.sysLogServerTimeZone = sysLogServerTimeZone
    }

    protected func initialize(message: Array<Byte>, length: Int64, socketAddress: SocketAddress,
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

            if (this.message[5].toString() == " ") {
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

                var end_place = message.size
                this.message = this.message[datelength..end_place]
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

    // TODO
    //parsePriority()
    //除了无参构造函数外，构造后需调用此函数，parse函数不能放在open类构造函数里
    protected func parse(): Unit {

        if(this.message.isEmpty()) {
            this.message = String.fromUtf8(this.rawBytes[0..rawLength])
        }

        if (this.message[0].toString() == "<") {
            var i: ?Int64 = this.message.indexOf('>')

            if (i.isSome() && i.getOrThrow() <= 4) {
                var rel_i = i.getOrThrow()
                var priorityStr = this.message[1..rel_i]

                var priority: Int64 = 0;
                try {
                    priority = Int64.tryParse(priorityStr).getOrThrow()
                    this.facility = priority >> 3
                    this.level = priority - (this.facility << 3)

                    this.message = this.message[rel_i + 1..message.size]

                    parseDate();
                } catch (e: NoneValueException) {
                    //
                }

                parseHost();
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

    // public String getCharSet() {
    //     return this.charSet;
    // }

}
