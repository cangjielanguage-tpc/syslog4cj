package syslog4cj.impl.message.processor

import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.common.SyslogUtility
import std.time.DateTime

public abstract class AbstractSyslogMessageProcessor <: SyslogMessageProcessorIF {
    protected var localName: String

    public init() {
        this.localName = SyslogUtility.getLocalName()
    }

    public func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64): Array<Byte> {
        return createPacketData(header, message, start, length, Array<Byte>(), Array<Byte>())
    }

    public func createPacketData(header: Array<Byte>, message: Array<Byte>, start: Int64, length: Int64,
        splitBeginText: Array<Byte>, splitEndText: Array<Byte>): Array<Byte> {
        var dataLength = header.size + length

        if (!splitBeginText.isEmpty()) {
            dataLength += splitBeginText.size
        }
        if (!splitEndText.isEmpty()) {
            dataLength += splitEndText.size
        }

        let data = Array<Byte>(dataLength, repeat: 0)
        header.copyTo(data, 0, 0, header.size)

        var pos = header.size
        if (!splitBeginText.isEmpty()) {
            splitBeginText.copyTo(data, 0, pos, splitBeginText.size)
            pos += splitBeginText.size
        }
        message.copyTo(data, start, pos, length)
        pos += length
        if (!splitEndText.isEmpty()) {
            splitEndText.copyTo(data, 0, pos, splitEndText.size)
        }
        return data
    }

    protected func appendPriority(builder: StringBuilder, facility: Int64, level: Int64) {
        let priority = facility | level

        builder.append("<")
        builder.append(priority)
        builder.append(">")
    }

    protected func appendLocalName(builder: StringBuilder, localName: ?String) {
        builder.append(localName ?? this.localName)
        builder.append(' ')
    }

    protected func appendTimestamp(builder: StringBuilder, datetime: DateTime): Unit
}
