package syslog4cj.impl.message.modifier.text

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF

/**
 * 后缀日志消息修饰器\n
 * 为日志消息添加统一后缀，支持自定义分隔符，
 * 适用于添加日志来源、环境标识等固定尾部信息。
 */
public class SuffixSyslogMessageModifier <: SyslogMessageModifierIF {
    /**
     * 要添加的后缀字符串
     */
    protected var suffix = ""
    
    /**
     * 消息内容与后缀间的分隔符（默认空格）
     */
    protected var delimiter = " "

    /**
     * 创建空后缀修饰器（实际不修改消息）
     */
    public init() {
        //
    }

    /**
     * 创建带指定后缀的修饰器（使用默认空格分隔符）
     * 
     * @param suffix 要添加的后缀字符串
     */
    public init(suffix: String) {
        this.suffix = suffix
    }

    /**
     * 创建带指定后缀和分隔符的修饰器
     * 
     * @param suffix 要添加的后缀字符串
     * @param delimiter 消息与后缀间的分隔符（非空）
     */
    public init(suffix: String, delimiter: String) {
        this.suffix = suffix
        if (!delimiter.isEmpty()) {
            this.delimiter = delimiter
        }
    }

    /**
     * 获取当前配置的后缀
     * 
     * @return 后缀字符串
     */
    public func getSuffix() {
        return this.suffix
    }

    /**
     * 设置新的后缀
     * 
     * @param suffix 新的后缀字符串
     */
    public func setSuffix(suffix: String) {
        this.suffix = suffix
    }

    /**
     * 修改日志消息：添加后缀
     * 
     * @param syslog Syslog实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 添加后缀后的消息（格式：原始消息 + 分隔符 + 后缀）
     * 
     * @note 若后缀为空或空白字符串，则返回原始消息
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        // 检查后缀是否有效（非空且非纯空白字符）
        if (this.suffix.trimAscii().isEmpty()) {
            return message
        }

        return message + this.delimiter + this.suffix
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