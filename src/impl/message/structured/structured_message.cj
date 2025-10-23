package syslog4cj.impl.message.structured

import syslog4cj.constants.STRUCTURED_DATA_NILVALUE
import syslog4cj.constants.STRUCTURED_DATA_EMPTY_VALUE
import std.collection.Map
import std.collection.HashMap
import std.overflow.WrappingOp

/**
 * RFC 5424 结构化 Syslog 消息实现类\n
 * 实现符合 RFC 5424 标准的结构化日志消息格式，
 * 支持消息 ID、结构化数据和消息体三部分。
 */
public class StructuredSyslogMessage <: StructuredSyslogMessageIF & ToString & Hashable & Equatable<StructuredSyslogMessage> {
    /**
     * 空结构化数据前缀（表示无结构化数据）
     */
    public static let EMPTY_STRUCTURED_DATA_PREFIX = "- - "
    
    /**
     * 空结构化数据前缀长度
     */
    public static let EMPTY_STRUCTURED_DATA_PREFIX_LENGTH = EMPTY_STRUCTURED_DATA_PREFIX.size

    /**
     * 消息标识符（MSGID）
     */
    private let messageId: String
    
    /**
     * 进程标识符（PROCID）
     */
    private let procId: String
    
    /**
     * 结构化数据
     */
    private let structuredData: HashMap<String, HashMap<String, String>>
    
    /**
     * 消息体（MSG）
     */
    private let message: String

    /**
     * 从字符串解析结构化 Syslog 消息
     * 
     * @param syslogMessageStr 符合 RFC 5424 格式的字符串
     * @return 解析后的结构化消息对象
     * @throws IllegalArgumentException 格式无效时抛出
     */
    public static func fromString(syslogMessageStr: String): StructuredSyslogMessage {
        // 处理空结构化数据情况
        if (syslogMessageStr.startsWith(EMPTY_STRUCTURED_DATA_PREFIX)) {
            return StructuredSyslogMessage("", "", HashMap<String, HashMap<String, String>>(),
                syslogMessageStr[EMPTY_STRUCTURED_DATA_PREFIX_LENGTH..])
        }

        // 定位结构化数据开始位置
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

    /**
     * 移除转义字符
     * 
     * @param str 原始字符串
     * @return 移除转义后的字符串
     */
    private static func unescape(str: String): String {
        // 优化：无转义字符直接返回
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

    /**
     * 在字符串中查找指定字符（跳过转义字符）
     * 
     * @param data 目标字符串
     * @param start 起始位置
     * @param chars 要查找的字符集合
     * @return 匹配位置（未找到返回 None）
     */
    public static func matchChar(data: String, start: Int64, chars: String): ?Int64 {
        var ptr = start
        while (ptr < data.size) {
            // 跳过转义字符
            if (data[ptr] == b'\\') {
                ptr++
                ptr++
                continue
            }

            // 检查是否匹配目标字符
            for (r in chars) {
                if (data[ptr] == r) {
                    return ptr
                }
            }
            ptr++
        }

        return None
    }

    /**
     * 检查字符串是否为可打印 ASCII 字符
     * 
     * @param value 待检查字符串
     * @return true=全部字符在33-126范围内
     */
    public static func isAsciiPrintable(value: String): Bool {
        for (r in value) {
            if (r < 33 || r > 126) {
                return false
            }
        }
        return true
    }

    /**
     * 空值保护（转为 NILVALUE）
     * 
     * @param value 原始值
     * @return 非空值原样返回，空值返回 "-"
     */
    public static func nilProtect(value: String): String {
        if (value.isAsciiBlank()) {
            return STRUCTURED_DATA_NILVALUE
        }
        return value
    }

    /**
     * 对结构化数据值进行转义
     * 
     * @param sb 字符串构建器
     * @param value 需要转义的值
     */
    public static func sdEscape(sb: StringBuilder, value: String) {
        for (r in value.runes()) {
            // 转义特殊字符：", \, ]
            if (r == r'"' || r == r'\\' || r == r']') {
                sb.append("\\")
            }
            sb.append(r)
        }
    }

    /**
     * 创建结构化消息实例
     * 
     * @param messageId 消息标识符
     * @param procId 进程标识符
     * @param structuredData 结构化数据
     * @param message 消息体
     */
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

    /**
     * 生成符合 RFC 5424 的消息字符串
     * 
     * @return 格式化的完整消息
     * @throws IllegalArgumentException 消息ID或参数名无效时抛出
     */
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
                    // 验证参数名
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

    /**
     * 获取消息标识符（MSGID）
     * 
     * @return 消息ID
     */
    public func getMessageId() {
        return this.messageId
    }

    /**
     * 获取结构化数据
     * 
     * @return 结构化数据映射
     */
    public func getStructuredData() {
        return this.structuredData
    }

    /**
     * 获取消息体（MSG）
     * 
     * @return 消息内容
     */
    public func getMessage() {
        return this.message
    }

    /**
     * 获取进程标识符（PROCID）
     * 
     * @return 进程ID
     */
    public func getProcId() {
        return procId
    }

    /**
     * 计算哈希值
     * 
     * @return 基于消息内容和结构化数据的哈希值
     */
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

    /**
     * 比较两个消息是否相等
     * 
     * @param right 比较对象
     * @return true=消息内容和结构化数据完全相等
     */
    public operator override func ==(right: StructuredSyslogMessage) {
        return message == right.message && messageId == right.messageId && structuredData == right.structuredData
    }

    /**
     * 转换为字符串表示（同 createMessage()）
     * 
     * @return 格式化后的消息字符串
     */
    public override func toString() {
        return createMessage()
    }
}