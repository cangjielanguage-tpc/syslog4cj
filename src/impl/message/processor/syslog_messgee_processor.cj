package syslog4cj.impl.message.processor

import syslog4cj.constants.SYSLOG_DATEFORMAT
import std.time.DateTime
import std.time.DateTimeFormat

/**
 * RFC 3164 标准 Syslog 消息处理器
 * <p>
 * 实现传统 BSD 格式的 Syslog 消息处理，
 * 提供默认的消息头生成功能。
 */
public class SyslogMessageProcessor <: AbstractSyslogMessageProcessor {
    /**
     * 单例实例
     */
    private static let INSTANCE = SyslogMessageProcessor()

    /**
     * 默认处理器实例
     */
    protected static var defaultInstance = INSTANCE

    /**
     * 设置默认处理器实例
     * 
     * @param messageProcessor 新的默认处理器
     */
    public static func setDefault(messageProcessor: SyslogMessageProcessor) {
        defaultInstance = messageProcessor
    }

    /**
     * 获取默认处理器实例
     * 
     * @return 当前默认处理器实例
     */
    public static func getDefault(): SyslogMessageProcessor {
        return defaultInstance
    }

    /**
     * 添加时间戳到字符串构建器（RFC 3164 格式）
     * 
     * @param builder 字符串构建器
     * @param datetime 日期时间对象
     * 
     * @note 格式："MMM dd HH:mm:ss"
     */
    public func appendTimestamp(builder: StringBuilder, datetime: DateTime) {
        let datePrefix = datetime.toString(SYSLOG_DATEFORMAT)
        builder.append(datePrefix)
    }

    /**
     * 创建 Syslog 消息头（使用当前时间）
     * 
     * @param facility 设施类型
     * @param level 日志级别
     * @param localName 本地主机名（可选）
     * @param sendLocalTimestamp 是否发送本地时间戳
     * @param sendLocalName 是否发送本地名称
     * @return 格式化的消息头字符串
     */
    public func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String {
        let builder = StringBuilder()

        // 添加优先级部分
        appendPriority(builder, facility, level)

        // 可选添加时间戳
        if (sendLocalTimestamp) {
            appendTimestamp(builder, DateTime.now())
        }

        // 可选添加主机名
        if (sendLocalName) {
            appendLocalName(builder, localName)
        }

        return builder.toString()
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
        let builder = StringBuilder()

        // 添加优先级部分
        appendPriority(builder, facility, level)
        
        // 添加时间戳
        appendTimestamp(builder, DateTime.now())

        // 可选添加主机名
        if (sendLocalName) {
            appendLocalName(builder, localName)
        }

        return builder.toString()
    }
}