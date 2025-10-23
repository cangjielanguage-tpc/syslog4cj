package syslog4cj.impl.message.modifier.text

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF

/**
 * 前缀日志消息修饰器\n
 * 为日志消息添加统一前缀，支持自定义分隔符，
 * 适用于添加应用名称、环境标识等固定信息。
 */
public class PrefixSyslogMessageModifier <: SyslogMessageModifierIF {
    /**
     * 要添加的前缀字符串
     */
    protected var prefix = "";
    
    /**
     * 前缀与消息内容间的分隔符（默认空格）
     */
    protected var delimiter = " ";

    /**
     * 创建空前缀修饰器（实际不修改消息）
     */
    public init() {
        //
    }

    /**
     * 创建带指定前缀的修饰器（使用默认空格分隔符）
     * 
     * @param prefix 要添加的前缀字符串
     */
    public init(prefix: String) {
        this.prefix = prefix
    }

    /**
     * 创建带指定前缀和分隔符的修饰器
     * 
     * @param prefix 要添加的前缀字符串
     * @param delimiter 前缀与消息间的分隔符（非空）
     */
    public init(prefix: String, delimiter: String) {
        this.prefix = prefix
        if (!delimiter.isEmpty()) {
            this.delimiter = delimiter
        }
    }

    /**
     * 获取当前配置的前缀
     * 
     * @return 前缀字符串
     */
    public func getPrefix() {
        return this.prefix
    }

    /**
     * 设置新的前缀
     * 
     * @param prefix 新的前缀字符串
     */
    public func setPrefix(prefix: String) {
        this.prefix = prefix
    }

    /**
     * 修改日志消息：添加前缀
     * 
     * @param syslog Syslog实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 添加前缀后的消息（格式：前缀 + 分隔符 + 原始消息）
     * 
     * @note 若前缀为空或空白字符串，则返回原始消息
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        // 检查前缀是否有效（非空且非纯空白字符）
        if (this.prefix.trimAscii().isEmpty()) {
            return message
        }
        return this.prefix + this.delimiter + message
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