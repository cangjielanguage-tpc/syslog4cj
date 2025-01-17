package syslog4cj.common

import std.time.DateTime

/**
 * SyslogMessageProcessorIF 提供了一个可扩展的接口，用于编写自定义的 Syslog4j 消息处理器。
 */
public interface SyslogMessageProcessorIF {

    /**
     * 创建Syslog消息头
     * @param facility facility值
     * @param level 日志级别值
     * @param localName 本地主机名
     * @param sendLocalTimestamp 是否发送本地时间戳
     * @param sendLocalName 是否发送本地主机名
     * @return Syslog消息头
     */
    func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String

    /**
     * 创建数据包
     * @param header 消息头
     * @param message 消息内容
     * @param start 起始位置
     * @param length 消息长度
     * @return 数据包
     */
    func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64): Array<Byte>

    /**
     * 创建数据包
     * @param header 消息头
     * @param message 消息内容
     * @param start 起始位置
     * @param length 消息长度
     * @param splitBeginText 分割开始文本
     * @param splitEndText 分割结束文本
     * @return 数据包
     */
    func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64,
        splitBeginText: Array<Byte>, splitEndText: Array<Byte>): Array<Byte>

    /**
     * 创建Syslog消息头
     * @param facility facility值
     * @param level 日志级别值
     * @param localName 本地主机名
     * @param sendLocalName 是否发送本地主机名
     * @param datetime 日期时间
     * @return Syslog消息头
     */
    func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalName: Bool, datetime: DateTime): String
}
