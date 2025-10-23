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
 * Syslog 服务器事件基础实现类\n
 * 提供 Syslog 事件的核心解析和存储功能，
 * 支持从字符串或字节数组解析标准 Syslog 事件。
 */
public open class SyslogServerEvent <: SyslogServerEventIF {
    /**
     * 默认日期格式（带前导零）\n
     * 格式：MMM dd HH:mm:ss yyyy
     * 示例：Sep 08 14:30:15 2023
     */
    public static let DATE_FORMAT = "MMM dd HH:mm:ss yyyy"
    
    /**
     * 短日期格式（无前导零）\n
     * 格式：MMM d HH:mm:ss yyyy
     * 示例：Sep 1 09:15:00 2023
     */
    public static let DATE_FORMAT_S = "MMM d HH:mm:ss yyyy"

    /**
     * 字符集（默认 UTF-8）
     */
    protected var charSet: String = "UTF-8"
    
    /**
     * 原始消息字符串
     */
    protected var rawString: String = String.empty
    
    /**
     * 原始字节数组
     */
    protected var rawBytes: Array<Byte> = Array<Byte>()
    
    /**
     * 原始数据长度
     */
    protected var rawLength: Int64 = -1
    
    /**
     * 事件时间戳（可选）
     */
    protected var date: ?DateTime = None
    
    /**
     * 日志级别
     */
    protected var level: Int64 = -1
    
    /**
     * 设施类型
     */
    protected var facility: Int64 = -1
    
    /**
     * 来源主机
     */
    protected var host: String = String.empty
    
    /**
     * 主机名是否已从消息中剥离
     */
    protected var _isHostStrippedFromMessage: Bool = false
    
    /**
     * 消息内容
     */
    protected var message: String = String.empty

    /**
     * 客户端套接字地址
     */
    protected var socketAddress: ?IPAddress = None

    /**
     * 服务器时区（可选）
     */
    protected var sysLogServerTimeZone: ?TimeZone = None

    /**
     * 受保护构造函数（供子类使用）
     */
    protected SyslogServerEvent() {
    }

    /**
     * 从字符串创建 Syslog 事件
     * 
     * @param message 原始消息字符串
     * @param socketAddress 客户端地址
     * @return 解析后的事件实例
     */
    public static func createSyslogServerEvent(message: String, socketAddress: IPAddress): SyslogServerEvent {
        let temp_SyslogServerEvent = SyslogServerEvent()
        temp_SyslogServerEvent.rawString = message
        temp_SyslogServerEvent.rawLength = message.size
        temp_SyslogServerEvent.socketAddress = socketAddress
        temp_SyslogServerEvent.message = message
        temp_SyslogServerEvent.parse()
        return temp_SyslogServerEvent
    }

    /**
     * 从字符串创建 Syslog 服务器事件（带时区）
     * 
     * @param message 原始消息字符串
     * @param socketAddress 客户端地址
     * @param sysLogServerTimeZone 服务器时区
     * @return 解析后的事件实例
     */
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

    /**
     * 从字节数组创建 Syslog 服务器事件,使用默认时区（UTC）
     * 
     * @param message 原始字节数组
     * @param length 有效数据长度
     * @param socketAddress 客户端地址
     * @return 解析后的事件实例 
     */
    public static func createSyslogServerEvent(message: Array<Byte>, length: Int64, socketAddress: IPAddress): SyslogServerEvent {
        let temp_SyslogServerEvent = SyslogServerEvent()
        temp_SyslogServerEvent.rawBytes = message
        temp_SyslogServerEvent.rawLength = length
        temp_SyslogServerEvent.socketAddress = socketAddress
        temp_SyslogServerEvent.parse()
        return temp_SyslogServerEvent
    }

    /**
     * 从字节数组创建 Syslog 服务器事件（带时区）
     * 
     * @param message 原始字节数组
     * @param length 有效数据长度
     * @param socketAddress 客户端地址
     * @param sysLogServerTimeZone 服务器时区
     * @return 解析后的事件实例
     */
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

    /**
     * 初始化字符串事件
     * 
     * @param message 原始消息字符串
     * @param socketAddress 客户端地址
     * @param sysLogServerTimeZone 服务器时区（可选）
     */
    protected func initialize(message: String, socketAddress: IPAddress, sysLogServerTimeZone: ?TimeZone): Unit {
        this.rawString = message
        this.rawLength = message.size
        this.socketAddress = socketAddress
        this.message = message
        this.sysLogServerTimeZone = sysLogServerTimeZone
    }

    /**
     * 初始化字节数组事件
     * 
     * @param message 原始字节数组
     * @param length 有效数据长度
     * @param socketAddress 客户端地址
     * @param sysLogServerTimeZone 服务器时区（可选）
     */
    protected func initialize(message: Array<Byte>, length: Int64, socketAddress: IPAddress,
        sysLogServerTimeZone: ?TimeZone): Unit {
        this.rawBytes = message
        this.rawLength = length
        this.socketAddress = socketAddress
        this.sysLogServerTimeZone = sysLogServerTimeZone
    }

    /**
     * 解析来源主机名
     * 
     * @note 默认实现：提取第一个空格前的部分
     */
    protected open func parseHost(): Unit {
        var i: ?Int64 = this.message.indexOf(" ")

        if (i.isSome()) {
            this.host = this.message[0..i.getOrThrow()].trimAscii()
        }
    }

    /**
     * 解析时间戳\n
     * 
     *支持两种格式：\n
     * 1. 传统格式（RFC 3164）：Sep 28 14:30:15\n
     * 2. ISO8601 格式：2023-09-28T14:30:15Z
     */
    protected open func parseDate(): Unit {
        var datelength = 16
        var dateFormatS: String = DATE_FORMAT
        var isDate8601: Bool = false

        if (this.message.size > datelength) {
            // 检查日期格式（是否有前导零）
            if (this.message[5] == b' ') {
                datelength = 15
                dateFormatS = DATE_FORMAT_S
            }

            // 检查是否为 ISO8601 格式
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
                // 解析失败时使用当前时间
                this.date = DateTime.nowUTC()
            }
        }

        parseHost()
    }

    /**
     * 解析传统格式日期
     * 
     * @param originalDate 原始日期字符串
     * @param dateLength 日期长度
     * @param format 日期格式
     * @return 解析后的日期时间对象
     */
    private func parseDateBasedOnFormat(originalDate: String, dateLength: Int64, format: String): DateTime {
        var year: String = DateTime.now().year.toString()
        var modifiedDate: String = originalDate + " " + year
        var dateFormat: DateTimeFormat = DateTimeFormat.of(format)

        // 添加时区信息
        if (sysLogServerTimeZone.isSome()) {
            modifiedDate = modifiedDate + " " + sysLogServerTimeZone.getOrThrow().toString()
            dateFormat = DateTimeFormat.of(format + " zzzz")
        }

        return DateTime.parse(modifiedDate, dateFormat)
    }

    /**
     * 解析 ISO8601 格式日期
     * 
     * @param date 日期字符串
     * @return 解析后的日期时间对象
     */
    private func parse8601Date(date: String): DateTime {
        // 补充缺失的时区信息
        if (!hasTimeZone(date) && sysLogServerTimeZone.isSome()) {
            return DateTime.parse(date + " " + sysLogServerTimeZone.getOrThrow().toString())
        }

        return DateTime.parse(date)
    }

    /**
     * 检查日期字符串是否包含时区信息
     * 
     * @param date 日期字符串
     * @return true=包含时区标识符
     */
    protected func hasTimeZone(date: String): Bool {
        var ini_size = date.size
        var mather: Matcher = Matcher(Regex(".*[Z+-].*"), date[ini_size - 6..ini_size])
        return mather.allCount() != 0
    }

    /**
     * 核心解析方法
     * 
     * <p>解析流程：
     * 1. 转换字节数组为字符串（如果需要）
     * 2. 解析优先级部分（如果存在）
     * 3. 解析日期和主机
     * </p>
     */
    protected func parse(): Unit {
        // 转换字节数组为字符串
        if (this.message.isEmpty()) {
            this.message = String.fromUtf8(this.rawBytes[0..rawLength])
        }

        // 解析优先级部分（<PRI>）
        if (this.message[0] == b'<') {
            match (this.message.indexOf('>')) {
                case Some(i) where i <= 4 =>
                    let priorityStr = this.message[1..i]
                    var priority: Int64 = 0
                    try {
                        priority = Int64.tryParse(priorityStr).getOrThrow()
                        // 提取设施和级别
                        this.facility = priority & (-1 << 3)	
                        this.level = priority - this.facility
                        // 移除优先级部分
                        this.message = this.message[i + 1..message.size]
                        // 解析日期和主机
                        parseDate()
                    } catch (e: NoneValueException) {
                        //
                    }
                    parseHost()
                case _ => ()
            }
        }
    }

    /**
     * 获取事件的设施代码
     * @return Syslog 设施代码
     */
    public func getFacility(): Int64 {
        return this.facility
    }

    /**
     * 设置事件的设施代码
     * @param facility 新的设施代码
     */
    public func setFacility(facility: Int64): Unit {
        this.facility = facility
    }
    /**
     * 获取原始字节数据
     * 
     * @return 原始字节数组
     */
    public func getRaw(): Array<Byte> {
        if (!this.rawString.isEmpty()) {
            return rawString.toArray()
        } else if (this.rawBytes.size == this.rawLength) {
            return this.rawBytes
        } else {
            // 截取有效长度
            var newRawBytes: Array<Byte> = Array<Byte>(this.rawLength, repeat: 0)
            this.rawBytes.copyTo(newRawBytes, 0, 0, this.rawLength)
            return newRawBytes;
        }
    }

    /**
     * 获取默认时区
     * 
     * @return 时区标识符（优先使用服务器时区）
     */
    protected func getDefaultServerZoneId(): String {
        if (sysLogServerTimeZone.isNone()) {
            return TimeZone.UTC.id
        }
        return sysLogServerTimeZone.getOrThrow().id
    }

    /**
     * 获取原始数据的长度
     * 
     * @return 原始数据的字节长度
     * 
     * @note 可能与实际字节数组长度不同（当只使用部分数组时）
     */
    public func getRawLength(): Int64 {
        return this.rawLength;
    }

    /**
     * 获取事件的时间戳
     * 
     * @return 事件发生时间（可能为空）
     * 
     * @note 如果解析失败可能返回空值
     */
    public func getDate(): ?DateTime {
        return this.date;
    }

    /**
     * 设置事件的时间戳
     * 
     * @param date 新的时间戳
     * 
     * @note 覆盖解析得到的原始时间戳
     */
    public func setDate(date: DateTime): Unit {
        this.date = date
    }

    /**
     * 获取事件的日志级别
     * 
     * @return Syslog 级别代码
     * 
     * @note 范围：0-7（对应 8 个级别）
     */
    public func getLevel(): Int64 {
        return this.level;
    }

    /**
     * 设置事件的日志级别
     * 
     * @param level 新的级别代码
     * 
     * @note 覆盖解析得到的原始级别
     */
    public func setLevel(level: Int64): Unit {
        this.level = level
    }

    /**
     * 获取事件来源主机名
     * 
     * @return 来源主机名或IP地址
     * 
     * @note 可能为空字符串（如果未解析到）
     */
    public func getHost(): String {
        return this.host
    }

    /**
     * 设置事件来源主机名
     * 
     * @param host 新的来源主机
     * 
     * @note 覆盖解析得到的原始主机名
     */
    public func setHost(host: String): Unit {
        this.host = host
    }

    /**
     * 检查主机名是否已从消息中剥离
     * 
     * @return true=主机名已从消息内容中移除
     */
    public func isHostStrippedFromMessage(): Bool {
        return _isHostStrippedFromMessage
    }

    /**
     * 获取事件的消息内容
     * 
     * @return 解析后的消息字符串
     */
    public func getMessage(): String {
        return this.message
    }

    /**
     * 设置事件的消息内容
     * 
     * @param message 新的消息内容
     */
    public func setMessage(message: String): Unit {
        this.message = message
    }
}