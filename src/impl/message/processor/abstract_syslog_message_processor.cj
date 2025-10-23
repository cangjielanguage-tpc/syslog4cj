package syslog4cj.impl.message.processor

import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.common.SyslogUtility
import std.time.DateTime

/**
 * Syslog 消息处理器的抽象基类\n
 * 提供消息头生成和数据包构建的通用实现，
 * 具体处理器应继承此类实现特定协议格式。
 */
public abstract class AbstractSyslogMessageProcessor <: SyslogMessageProcessorIF {
    /**
     * 本地主机名（默认自动获取）
     */
    protected var localName: String

    /**
     * 创建处理器实例（自动获取本地主机名）
     */
    public init() {
        this.localName = SyslogUtility.getLocalName()
    }

    /**
     * 创建完整数据包字节数组
     * 
     * @param header 消息头字节数组
     * @param message 消息体字节数组
     * @param start 消息体起始位置
     * @param length 消息体长度
     * @return 组合后的完整数据包
     */
    public func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64): Array<Byte> {
        return createPacketData(header, message, start, length, Array<Byte>(), Array<Byte>())
    }

    /**
     * 创建带分隔符的完整数据包字节数组
     * 
     * @param header 消息头字节数组
     * @param message 消息体字节数组
     * @param start 消息体起始位置
     * @param length 消息体长度
     * @param splitBeginText 消息体开始分隔符
     * @param splitEndText 消息体结束分隔符
     * @return 组合后的完整数据包
     */
    public func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64,
        splitBeginText: Array<Byte>, splitEndText: Array<Byte>): Array<Byte> {
        // 计算总长度
        var dataLength = header.size + length

        if (!splitBeginText.isEmpty()) {
            dataLength += splitBeginText.size
        }
        if (!splitEndText.isEmpty()) {
            dataLength += splitEndText.size
        }

        // 创建目标数组
        let data = Array<Byte>(dataLength, repeat: 0)
        
        // 复制消息头
        header.copyTo(data, 0, 0, header.size)

        var pos = header.size
        
        // 添加开始分隔符
        if (!splitBeginText.isEmpty()) {
            splitBeginText.copyTo(data, 0, pos, splitBeginText.size)
            pos += splitBeginText.size
        }
        
        // 复制消息体
        message.copyTo(data, start, pos, length)
        pos += length
        
        // 添加结束分隔符
        if (!splitEndText.isEmpty()) {
            splitEndText.copyTo(data, 0, pos, splitEndText.size)
        }
        
        return data
    }

    /**
     * 添加优先级部分到字符串构建器
     * 
     * @param builder 字符串构建器
     * @param facility 设施类型
     * @param level 日志级别
     */
    protected func appendPriority(builder: StringBuilder, facility: Int64, level: Int64) {
        let priority = facility | level

        builder.append("<")
        builder.append(priority)
        builder.append(">")
    }

    /**
     * 添加主机名到字符串构建器
     * 
     * @param builder 字符串构建器
     * @param localName 可选主机名（若为空使用默认主机名）
     */
    protected func appendLocalName(builder: StringBuilder, localName: ?String) {
        builder.append(localName ?? this.localName)
        builder.append(' ')
    }

    /**
     * 添加时间戳到字符串构建器（抽象方法）
     * 
     * @param builder 字符串构建器
     * @param datetime 日期时间对象
     */
    protected func appendTimestamp(builder: StringBuilder, datetime: DateTime): Unit
}
