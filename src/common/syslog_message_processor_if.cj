package syslog4cj.common

import std.time.DateTime

/**
 * SyslogMessageProcessorIF 提供了一个可扩展的接口，用于编写自定义的 Syslog4j 消息处理器。
 */
public interface SyslogMessageProcessorIF {
    func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String

    func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64): Array<Byte>

    func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64,
        splitBeginText: Array<Byte>, splitEndText: Array<Byte>): Array<Byte>

    func createSyslogHeader(facility: Int64, level: Int64, localName: ?String, sendLocalName: Bool, datetime: DateTime): String
}
