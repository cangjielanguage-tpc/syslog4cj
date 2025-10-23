package syslog4cj.impl.message.processor.structured

import syslog4cj.impl.message.processor.AbstractSyslogMessageProcessor
import syslog4cj.impl.message.processor.SyslogMessageProcessor
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import syslog4cj.constants.STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE
import syslog4cj.constants.STRUCTURED_DATA_PROCESS_ID_DEFAULT_VALUE
import syslog4cj.constants.SYSLOG_DATEFORMAT_STRUCTURED
import std.time.DateTime
import std.time.DateTimeFormat

/**
 * 结构化 Syslog 消息处理器\n
 * 实现 RFC 5424 结构化日志消息处理，
 * 提供默认的消息头生成和格式化功能。
 */
public class StructuredSyslogMessageProcessor <: AbstractSyslogMessageProcessor {
    /**
     * 协议版本号（固定为 RFC 5424 标准版本）
     */
    public static let VERSION = "1"

    /**
     * 单例实例
     */
    private static let INSTANCE = StructuredSyslogMessageProcessor()

    /**
     * 默认处理器实例
     */
    protected static var defaultInstance = INSTANCE

    /**
     * 应用名称（APP-NAME 字段）
     */
    private var applicationName = STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE
    
    /**
     * 进程标识符（PROCID 字段）
     */
    private var processId = STRUCTURED_DATA_PROCESS_ID_DEFAULT_VALUE
    
    /**
     * 日期时间格式化器
     */
    private var dateTimeFormat = DateTimeFormat.of(SYSLOG_DATEFORMAT_STRUCTURED)

    /**
     * 设置默认处理器实例
     * 
     * @param messageProcessor 新的默认处理器
     */
    public static func setDefault(messageProcessor: StructuredSyslogMessageProcessor) {
        defaultInstance = messageProcessor
    }
    
    /**
     * 获取默认处理器实例
     * 
     * @return 当前默认处理器实例
     */
    public static func getDefault() {
        return defaultInstance
    }

    /**
     * 创建默认配置的处理器
     */
    public init() {
        super()
    }

    /**
     * 创建指定应用名称的处理器
     * 
     * @param applicationName 应用名称（APP-NAME）
     */
    public init(applicationName: String) {
        super()
        this.applicationName = applicationName
    }

    /**
     * 获取日期时间格式化器
     * 
     * @return 当前日期时间格式化器实例
     */
    public func getDateTimeFormatter() {
        return dateTimeFormat
    }

    /**
     * 设置日期时间格式化器
     * 
     * @param dateTimeFormatter 新的日期时间格式化器
     */
    public func setDateTimeFormatter(dateTimeFormatter: DateTimeFormat) {
        this.dateTimeFormat = dateTimeFormatter
    }

    /**
     * 获取应用名称
     * 
     * @return 当前应用名称（APP-NAME）
     */
    public func getApplicationName() {
        return this.applicationName
    }

    /**
     * 设置应用名称
     * 
     * @param applicationName 新的应用名称
     */
    public func setApplicationName(applicationName: String) {
        this.applicationName = applicationName
    }

    /**
     * 获取进程标识符
     * 
     * @return 当前进程标识符（PROCID）
     */
    public func getProcessId() {
        return this.processId
    }

    /**
     * 设置进程标识符
     * 
     * @param processId 新的进程标识符
     */
    public func setProcessId(processId: String) {
        this.processId = processId
    }

    /**
     * 追加时间戳到字符串构建器
     * 
     * @param builder 字符串构建器
     * @param datetime 日期时间对象
     */
    public func appendTimestamp(builder: StringBuilder, datetime: DateTime) {
        builder.append(datetime.toString(this.dateTimeFormat))
        builder.append(' ')
    }

    /**
     * 创建 Syslog 消息头（使用当前时间）
     * 
     * @param facility 设施类型
     * @param level 日志级别
     * @param localName 本地主机名（可选）
     * @param sendLocalTimestamp 是否发送本地时间戳（忽略）
     * @param sendLocalName 是否发送本地名称
     * @return 格式化的消息头字符串
     */
    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String {
        return createSyslogHeaderInner(facility, level, localName, DateTime.now())
    }

    /**
     * 创建 Syslog 消息头（指定时间）
     * 
     * @param facility 设施类型
     * @param level 日志级别
     * @param localName 本地主机名（可选）
     * @param sendLocalName 是否发送本地名称
     * @param datetime 指定的日期时间
     * @return 格式化的消息头字符串
     */
    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalName: Bool,
        datetime: DateTime): String {
        return createSyslogHeaderInner(facility, level, localName, datetime)
    }

    /**
     * 创建 Syslog 消息头核心实现
     * 
     * @param facility 设施类型
     * @param level 日志级别
     * @param localName 本地主机名（可选）
     * @param datetime 日期时间对象
     * @return 格式化的消息头字符串
     */
    private func createSyslogHeaderInner(facility: Int64, level: Int64, localName: ?String, datetime: DateTime): String {
        let builder = StringBuilder()
        
        // 添加优先级部分
        appendPriority(builder, facility, level)
        
        // 添加版本号
        builder.append(VERSION)
        builder.append(' ')
        
        // 添加时间戳
        appendTimestamp(builder, datetime)
        
        // 添加主机名
        appendLocalName(builder, localName)
        
        // 添加应用名称
        builder.append(StructuredSyslogMessage.nilProtect(this.applicationName))
        builder.append(' ')
        
        // 添加进程ID
        builder.append(StructuredSyslogMessage.nilProtect(this.processId))
        builder.append(' ')
        
        return builder.toString()
    }
}