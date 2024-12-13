package syslog4cj

import std.time.DateTime

/**
 * SyslogMessageProcessorIF 提供了一个可扩展的接口，用于编写自定义的 Syslog4j 消息处理器。
 */
public interface SyslogMessageProcessorIF {
    func createSyslogHeader(facility: Int32, level: Int32, localName: String, sendLocalTimestamp: Bool,
        sendLocalName: Bool): String

    func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int32, length: Int32): Array<Byte>

    func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int32, length: Int32,
        splitBeginText: Array<Byte>, splitEndText: Array<Byte>): Array<Byte>

    func createSyslogHeader(facility: Int32, level: Int32, localName: String, sendLocalName: Bool, datetime: DateTime): String
}
