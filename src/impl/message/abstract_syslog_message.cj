package syslog4cj.impl.message

import syslog4cj.common.SyslogMessageIF
import std.time.DateTime
import std.net.IPv4Address

/**
 * Syslog 消息的抽象基类\n
 * 提供通用字段和默认实现，
 * 用于构建符合 RFC 3164 或 RFC 5424 标准的日志消息。
 */
public abstract class AbstractSyslogMessage <: SyslogMessageIF {
    /**
     * 未定义字段的默认值
     */
    public static let UNDEFINED = "undefined"
    
    /**
     * 默认日期格式（RFC 3164 风格）
     */
    public static let DEFAULT_DATE_FORMAT = "yyyy/MM/dd"
    
    /**
     * 默认时间格式
     */
    public static let DEFAULT_TIME_FORMAT = "HH:mm:ss"
    
    /**
     * 默认字段分隔符
     */
    public static let DEFAULT_DELIMITER = " "
    
    /**
     * 默认分隔符替换字符
     */
    public static let DEFAULT_REPLACE_DELIMITER = "_"

    /**
     * 获取字段分隔符
     * 
     * @return 字段间使用的分隔符（默认空格）
     */
    protected func getDelimiter() {
        return DEFAULT_DELIMITER
    }

    /**
     * 获取分隔符替换字符
     * 
     * @return 用于替换字段值中分隔符的字符（默认下划线）
     */
    protected func getReplaceDelimiter() {
        return DEFAULT_REPLACE_DELIMITER
    }

    /**
     * 获取日期格式
     * 
     * @return 日期格式化字符串（默认 "yyyy/MM/dd"）
     */
    protected func getDateFormat() {
        return DEFAULT_DATE_FORMAT
    }

    /**
     * 获取时间格式
     * 
     * @return 时间格式化字符串（默认 "HH:mm:ss"）
     */
    protected func getTimeFormat() {
        return DEFAULT_TIME_FORMAT
    }

    /**
     * 生成当前日期字符串
     * 
     * @return 格式化的当前日期
     */
    protected func generateDate() {
        return DateTime.now().toString(getDateFormat())
    }

    /**
     * 生成当前时间字符串
     * 
     * @return 格式化的当前时间
     */
    protected func generateTime() {
        return DateTime.now().toString(getTimeFormat())
    }

    /**
     * 生成日期和时间字符串
     * 
     * @param dateTime 日期时间对象
     * @return [日期字符串, 时间字符串]
     */
    protected func generateDateAndTime(dateTime: DateTime) {
        let date = dateTime.toString(getDateFormat())
        let time = dateTime.toString(getTimeFormat())
        return [date, time]
    }

    /**
     * 获取本地主机名
     * 
     * @return 本地主机名（获取失败返回 UNDEFINED）
     */
    protected func generateLocalHostName() {
        var localHostName = UNDEFINED
        try {
            localHostName = IPv4Address.localhost.hostName.getOrThrow()
        } catch (_) {
            //
        }
        return localHostName
    }

    /**
     * 替换字段值中的分隔符
     * 
     * @param fieldName 字段名（用于日志）
     * @param fieldValue 原始字段值
     * @param delimiter 要替换的分隔符
     * @param replaceDelimiter 替换字符
     * @return 替换后的安全字段值
     */
    protected func replaceDelimiter(fieldName: String, fieldValue: String, delimiter: String, replaceDelimiter: String) {
        return fieldValue.replace(delimiter, replaceDelimiter)
    }

    /**
     * 创建完整日志消息（抽象方法）
     * 
     * @return 格式化的日志消息字符串
     */
    public func createMessage(): String
}