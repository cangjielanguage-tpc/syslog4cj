package syslog4cj.impl.message.structured

import syslog4cj.constants.STRUCTURED_DATA_NILVALUE
import syslog4cj.constants.STRUCTURED_DATA_EMPTY_VALUE
import std.collection.Map
import std.collection.HashMap
import std.overflow.WrappingOp

public class StructuredSyslogMessage <: StructuredSyslogMessageIF & ToString & Hashable & Equatable<StructuredSyslogMessage> {
    public static let EMPTY_STRUCTURED_DATA_PREFIX = "- - "
    public static let EMPTY_STRUCTURED_DATA_PREFIX_LENGTH = EMPTY_STRUCTURED_DATA_PREFIX.size

    private let messageId: String
    private let procId: String
    private let structuredData: HashMap<String, HashMap<String, String>>
    private let message: String

    public static func fromString(syslogMessageStr: String): StructuredSyslogMessage {
        if (syslogMessageStr.startsWith(EMPTY_STRUCTURED_DATA_PREFIX)) {
            return StructuredSyslogMessage("", "", HashMap<String, HashMap<String, String>>(),
                syslogMessageStr[EMPTY_STRUCTURED_DATA_PREFIX_LENGTH..])
        }

        var start = syslogMessageStr.indexOf("[").getOrThrow {
            IllegalArgumentException("Invalid Syslog string format: " + syslogMessageStr)
        }
        var end = -1

        //SYSLOG HEADER
        // Divide the string in 2 sections
        let syslogHeader = syslogMessageStr[0..start]
        // Split into tokens
        let tokens = syslogHeader.split(" ")

        // Check number of tokens must be 2: [id,""] -- rest of the header should already
        // be stripped
        if (tokens.size != 2 || !tokens[1].isEmpty()) {
            throw IllegalArgumentException("Invalid Syslog string format: " + syslogMessageStr)
        }
        let messageId = if (tokens[0] == STRUCTURED_DATA_NILVALUE) {
            ""
        } else {
            tokens[0]
        }

        //STRUCTURED_DATA
        let structuredData = HashMap<String, HashMap<String, String>>()
        if (let Some(idx) <- syslogMessageStr.indexOf(STRUCTURED_DATA_EMPTY_VALUE)) {
            end = idx + 4
        } else {
            while (start < syslogMessageStr.size && matchChar(syslogMessageStr, start, "[") == start) {
                end = matchChar(syslogMessageStr, start, "]").getOrThrow {
                    IllegalArgumentException("Invalid structured data in syslog message '${syslogMessageStr}'")
                }

                let keyEnd = matchChar(syslogMessageStr, start + 1, "] ").getOrThrow() // Key can be terminated by a space (then more fields to follow) or a ']'
                let key = syslogMessageStr[start + 1..keyEnd]
                start = keyEnd
                let keyMap = HashMap<String, String>()
                while (start < end) {
                    if (syslogMessageStr[start] != b' ') {
                        throw IllegalArgumentException(
                            "Invalid structured data in syslog message '${syslogMessageStr}'")
                    }
                    start = start + 1 // Start points at the space behind either the key or the previous value
                    let equalsIndex = syslogMessageStr.indexOf("=", start).getOrThrow {
                        IllegalArgumentException("Invalid structured data in syslog message '${syslogMessageStr}'")
                    } // Equals terminates the field name.
                    if (equalsIndex > end || syslogMessageStr[equalsIndex + 1] != b'"') {
                        throw IllegalArgumentException(
                            "Invalid structured data in syslog message '${syslogMessageStr}'")
                    }

                    // Look for the end of the value. It needs to be terminated by '"'
                    let valueEnd = matchChar(syslogMessageStr, equalsIndex + 2, '"').getOrThrow {
                        IllegalArgumentException("Invalid structured data in syslog message '${syslogMessageStr}'")
                    }
                    if (valueEnd > end) {
                        throw IllegalArgumentException(
                            "Invalid structured data in syslog message '${syslogMessageStr}'")
                    }

                    keyMap.put(
                        syslogMessageStr[start..equalsIndex],
                        unescape(syslogMessageStr[equalsIndex + 2..valueEnd])
                    )

                    start = valueEnd + 1
                }
                start++
                structuredData.put(key, keyMap)
            }
        }

        //MESSAGE
        let message: String = if ((end + 2) <= syslogMessageStr.size) {
            syslogMessageStr[end + 2..]
        } else {
            ""
        }

        return StructuredSyslogMessage(messageId, "", structuredData, message)
    }

    private static func unescape(str: String): String {
        if (!str.contains("\\")) {
            return str
        }

        let sb = StringBuilder()
        for (r in str.runes()) {
            if (r == r'\\') {
                continue
            }
            sb.append(r)
        }
        return sb.toString()
    }

    public static func matchChar(data: String, start: Int64, chars: String): ?Int64 {
        var ptr = start
        while (ptr < data.size) {
            if (data[ptr] == b'\\') {
                ptr++
                ptr++
                continue
            }

            for (r in chars) {
                if (data[ptr] == r) {
                    return ptr
                }
            }
            ptr++
        }

        return None
    }

    public static func isAsciiPrintable(value: String): Bool {
        for (r in value) {
            if (r < 33 || r > 126) {
                return false
            }
        }
        return true
    }

    public static func nilProtect(value: String): String {
        if (value.isAsciiBlank()) {
            return STRUCTURED_DATA_NILVALUE
        }
        return value
    }

    public static func sdEscape(sb: StringBuilder, value: String) {
        for (r in value.runes()) {
            if (r == r'"' || r == r'\\' || r == r']') {
                sb.append("\\")
            }
            sb.append(r)
        }
    }

    public init(
        messageId: String,
        procId: String,
        structuredData: ?HashMap<String, HashMap<String, String>>,
        message: String
    ) {
        this.messageId = messageId
        this.procId = procId
        this.structuredData = structuredData ?? HashMap<String, HashMap<String, String>>()
        this.message = message
    }

    public override func createMessage(): String {
        if (!isAsciiPrintable(getMessageId())) {
            throw IllegalArgumentException("Invalid message id: " + getMessageId())
        }

        let sb = StringBuilder()

        sb.append(nilProtect(getMessageId()))
        sb.append(" ")

        if (getStructuredData().isEmpty()) {
            // This is not desired, but rsyslogd does not store version 1 syslog
            // message correctly if
            // there is no
            // structured data present
            sb.append(STRUCTURED_DATA_EMPTY_VALUE)
        }

        for ((sdId, sdParams) in getStructuredData()) {
            if (sdId.isAsciiBlank() || !isAsciiPrintable(sdId)) {
                throw IllegalArgumentException("Invalid structured data id: " + sdId)
            }

            sb.append("[")
            sb.append(sdId)

            for ((name, value) in sdParams) {
                if (sdId.isAsciiBlank() || !isAsciiPrintable(name)) {
                    throw IllegalArgumentException("Invalid structured data parameter name: " + name)
                }

                sb.append(" ")
                sb.append(name)
                sb.append('="')
                sdEscape(sb, value)
                sb.append('"')
            }
            sb.append("]")
        }

        if (!getMessage().isEmpty()) {
            sb.append(" ")
            sb.append(nilProtect(getMessage()))
        }

        return sb.toString()
    }

    public func getMessageId() {
        return this.messageId
    }

    public func getStructuredData() {
        return this.structuredData
    }

    public func getMessage() {
        return this.message
    }

    public func getProcId() {
        return procId
    }

    public override func hashCode(): Int64 {
        let prime = 31
        var result = 1
        result = prime.wrappingMul(result).wrappingAdd(message.hashCode())
        result = prime.wrappingMul(result).wrappingAdd(messageId.hashCode())
        if (!structuredData.isEmpty()) {
            result = prime.wrappingMul(result)
            for ((sdId, sdParams) in structuredData) {
                var subResult = prime.wrappingMul(sdId.hashCode())
                for ((name, value) in sdParams) {
                    subResult = subResult.wrappingAdd(prime.wrappingMul(name.hashCode()).wrappingAdd(value.hashCode()))
                }
                result = result.wrappingAdd(subResult)
            }
        }

        return result
    }

    public operator override func ==(right: StructuredSyslogMessage) {
        return message == right.message && messageId == right.messageId && structuredData == right.structuredData
    }

    public override func toString() {
        return createMessage()
    }
}
