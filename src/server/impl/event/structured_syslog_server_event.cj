package syslog4cj.server.impl.event

import syslog4cj.constants.*
import std.time.DateTime
import std.time.DateTimeFormat
import std.net.SocketAddress
import std.time.TimeZone
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import std.net.IPAddress

/**
 * 结构化 Syslog 服务器事件类
 * <p>
 * 扩展基础 Syslog 事件类，增加对结构化数据字段的支持，
 * 包括应用名称、进程 ID 等 RFC 5424 标准字段。
 */
public class StructuredSyslogServerEvent <: SyslogServerEvent {
    /**
     * 应用名称
     */
    protected var applicationName: String = STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE
    
    /**
     * 进程标识符
     */
    protected var processId = String.empty
    
    /**
     * 日期时间格式化器（可选）
     */
    protected var dateTimeFormatter: ?DateTimeFormat = None

    /**
     * 创建结构化事件（字节数组输入）
     * 
     * @param message 原始字节数组
     * @param length 有效数据长度
     * @param inetAddress 来源 IP 地址
     */
    public init(message: Array<Byte>, length: Int64, inetAddress: IPAddress) {
        super()
        initialize(message, length, inetAddress, None)
        parse()
    }

    /**
     * 创建结构化事件（字节数组输入 + 时区）
     * 
     * @param message 原始字节数组
     * @param length 有效数据长度
     * @param inetAddress 来源 IP 地址
     * @param sysLogServerTimeZone 服务器时区
     */
    public init(message: Array<Byte>, length: Int64, inetAddres: IPAddress, sysLogServerTimeZone: TimeZone) {
        super()
        initialize(message, length, inetAddres, sysLogServerTimeZone)
        parse()
    }

    /**
     * 创建结构化事件（字符串输入）
     * 
     * @param message 日志消息字符串
     * @param inetAddress 来源 IP 地址
     */
    public init(message: String, inetAddress: IPAddress) {
        super()
        initialize(message, inetAddress, None)
        parse()
    }
    
    /**
     * 创建结构化事件（字符串输入 + 时区）
     * 
     * @param message 日志消息字符串
     * @param inetAddress 来源 IP 地址
     * @param sysLogServerTimeZone 服务器时区
     */
    public StructuredSyslogServerEvent(message: String, inetAddress: IPAddress, sysLogServerTimeZone: TimeZone) {
        super()
        initialize(message, inetAddress, sysLogServerTimeZone)
        parse()
    }

    /**
     * 获取日期时间格式化器
     * 
     * @return 日期时间格式化器实例（默认使用结构化格式）
     */
    public func getDateTimeFormatter(): DateTimeFormat {
        if (dateTimeFormatter.isNone()) {
            this.dateTimeFormatter = DateTimeFormat.of(SYSLOG_DATEFORMAT_STRUCTURED)
        }

        return dateTimeFormatter.getOrThrow()
    }

    /**
     * 设置日期时间格式化器
     * 
     * @param dateTimeFormatter 新的日期时间格式字符串
     */
    public func setDateTimeFormatter(dateTimeFormatter: String) {
        this.dateTimeFormatter = DateTimeFormat.of(dateTimeFormatter)
    }

    /**
     * 解析应用名称字段
     * 
     * @note 从消息开头提取第一个空格前的部分作为应用名称
     */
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

    /**
     * 解析进程标识符字段
     */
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

    /**
     * 解析日期时间字段
     */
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

    /**
     * 解析主机名字段
     * 
     * @note 从消息开头提取第一个空格前的部分作为主机名
     */
    protected func parseHost(): Unit {
        var i = this.message.indexOf(' ')
        
        if (i.isSome()) {
            var rel_i = i.getOrThrow()
            this.host = this.message[0..rel_i].trimAscii()
            this.message = this.message[rel_i + 1..message.size]
            parseApplicationName()
        }
    }

    /**
     * 获取应用名称
     * 
     * @return 应用名称
     */
    public func getApplicationName(): String {
        return this.applicationName
    }

    /**
     * 获取进程标识符
     * 
     * @return 进程 ID
     */
    public func getProcessId(): String {
        return this.processId
    }

    /**
     * 获取结构化消息对象,解析失败时返回包含原始消息的默认对象
     * 
     * @return 解析后的结构化消息
     */
    public func getStructuredMessage(): StructuredSyslogMessage {
        try {
            return StructuredSyslogMessage.fromString(getMessage())
        } catch (e: IllegalArgumentException) {
            return StructuredSyslogMessage(String.empty, String.empty, None, getMessage())
        }
    }
}
