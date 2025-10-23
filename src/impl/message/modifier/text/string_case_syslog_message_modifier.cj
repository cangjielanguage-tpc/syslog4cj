package syslog4cj.impl.message.modifier.text

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogRuntimeException

/**
 * 字符串大小写转换日志修饰器\n
 * 将日志消息统一转换为全大写或全小写格式，
 * 仅支持 ASCII 字符集的大小写转换。
 */
public class StringCaseSyslogMessageModifier <: SyslogMessageModifierIF {
    /**
     * 小写转换模式标识
     */
    public static let LOWER_CASE: UInt8 = 0
    
    /**
     * 大写转换模式标识
     */
    public static let UPPER_CASE: UInt8 = 1

    /**
     * 预定义的小写转换修饰器实例
     */
    public static let LOWER:StringCaseSyslogMessageModifier = StringCaseSyslogMessageModifier(LOWER_CASE)
    
    /**
     * 预定义的大写转换修饰器实例
     */
    public static let UPPER:StringCaseSyslogMessageModifier = StringCaseSyslogMessageModifier(UPPER_CASE)

    /**
     * 当前大小写转换模式
     */
    protected var stringCase = LOWER_CASE

    /**
     * 创建指定模式的修饰器
     * 
     * @param stringCase 转换模式（LOWER_CASE 或 UPPER_CASE）
     * @throws SyslogRuntimeException 无效模式值时抛出
     */
    public StringCaseSyslogMessageModifier(stringCase: UInt8) {
        this.stringCase = stringCase

        // 验证模式值有效性
        if (stringCase < LOWER_CASE || stringCase > UPPER_CASE) {
            throw SyslogRuntimeException("stringCase must be LOWER_CASE (0) or UPPER_CASE (1)")
        }
    }

    /**
     * 修改日志消息：转换大小写
     * 
     * @param syslog Syslog实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 转换大小写后的消息
     * 
     * @note 仅处理非空消息，空消息直接返回
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        var _message = message

        if (!message.isEmpty()) {
            if (this.stringCase == LOWER_CASE) {
                _message = _message.toAsciiLower()

            } else if (this.stringCase == UPPER_CASE) {
                _message = _message.toAsciiUpper()
            }
        }

        return _message
    }

    /**
     * 消息验证（始终通过）
     * 
     * @param message 待验证消息
     * @return 总是返回 true
     */
    public func verify(message: String): Bool {
        return true
    }
}
