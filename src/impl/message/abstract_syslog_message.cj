package syslog4cj.impl.message

import syslog4cj.common.SyslogMessageIF
import std.time.DateTime
import std.net.IPv4Address

public abstract class AbstractSyslogMessage <: SyslogMessageIF {
    public static let UNDEFINED = "undefined"
    public static let DEFAULT_DATE_FORMAT = "yyyy/MM/dd"
    public static let DEFAULT_TIME_FORMAT = "HH:mm:ss"
    public static let DEFAULT_DELIMITER = " "
    public static let DEFAULT_REPLACE_DELIMITER = "_"

    protected func getDelimiter() {
        return DEFAULT_DELIMITER
    }

    protected func getReplaceDelimiter() {
        return DEFAULT_REPLACE_DELIMITER
    }

    protected func getDateFormat() {
        return DEFAULT_DATE_FORMAT
    }

    protected func getTimeFormat() {
        return DEFAULT_TIME_FORMAT
    }

    protected func generateDate() {
        return DateTime.now().toString(getDateFormat())
    }

    protected func generateTime() {
        return DateTime.now().toString(getTimeFormat())
    }

    protected func generateDateAndTime(dateTime: DateTime) {
        let date = dateTime.toString(getDateFormat())
        let time = dateTime.toString(getTimeFormat())
        return [date, time]
    }

    protected func generateLocalHostName() {
        var localHostName = UNDEFINED
        try {
            localHostName = IPv4Address.localhost.hostName.getOrThrow()
        } catch (_) {
            //
        }
        return localHostName
    }

    protected func replaceDelimiter(fieldName: String, fieldValue: String, delimiter: String, replaceDelimiter: String) {
        return fieldValue.replace(delimiter, replaceDelimiter)
    }

    public func createMessage(): String
}
