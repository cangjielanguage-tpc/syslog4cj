package syslog4cj.impl.message.modifier.sequential

import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifierConfig
import syslog4cj.constants.*

/**
 * 顺序号日志消息修饰器的配置类\n
 * 用于配置 SequentialSyslogMessageModifier 的顺序号生成规则，
 * 包括序号范围、填充规则和前后缀设置。
 */
public class SequentialSyslogMessageModifierConfig <: AbstractSyslogMessageModifierConfig {
    /**
     * 起始序号（默认为 {@link #SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_FIRST_NUMBER_DEFAULT}）
     */
    protected var firstNumber = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_FIRST_NUMBER_DEFAULT
    
    /**
     * 结束序号（默认为 {@link #SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_LAST_NUMBER_DEFAULT}）
     */
    protected var lastNumber = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_LAST_NUMBER_DEFAULT
    
    /**
     * 填充字符（默认为 {@link #SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_PAD_CHAR_DEFAULT}）
     */
    protected var padChar = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_PAD_CHAR_DEFAULT
    
    /**
     * 是否启用填充（默认为 {@link #SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_USE_PADDING_DEFAULT}）
     */
    protected var usePadding = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_USE_PADDING_DEFAULT

    /**
     * 创建默认配置实例
     * 
     * @return 预配置的默认实例
     */
    public static func createDefault(): SequentialSyslogMessageModifierConfig{
        var modifierConfig = SequentialSyslogMessageModifierConfig()
        return modifierConfig
    }

    /**
     * 构造函数（初始化默认前后缀）
     */
    public init() {
        setPrefix(SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_PREFIX_DEFAULT)
        setSuffix(SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_SUFFIX_DEFAULT)
    }

    /**
     * 获取结束序号的位数
     * 
     * @return 结束序号的数字位数（用于填充计算）
     */
    public func getLastNumberDigits() {
        return this.lastNumber.toString().size
    }

    /**
     * 获取起始序号
     * 
     * @return 当前起始序号
     */
    public func getFirstNumber() {
        return this.firstNumber
    }

    /**
     * 设置起始序号
     * 
     * @param firstNumber 新的起始序号（必须小于当前结束序号）
     */
    public func setFirstNumber(firstNumber: Int64) {
        if (firstNumber < this.lastNumber) {
            this.firstNumber = firstNumber
        }
    }

    /**
     * 获取结束序号
     * 
     * @return 当前结束序号
     */
    public func getLastNumber() {
        return this.lastNumber;
    }

    /**
     * 设置结束序号
     * 
     * @param lastNumber 新的结束序号（必须大于当前起始序号）
     */
    public func setLastNumber(lastNumber: Int64) {
        if (lastNumber > this.firstNumber) {
            this.lastNumber = lastNumber
        }
    }

    /**
     * 检查是否启用填充
     * 
     * @return true=启用填充，false=禁用填充
     */
    public func isUsePadding() {
        return this.usePadding
    }

    /**
     * 设置是否启用填充
     * 
     * @param usePadding 是否启用填充
     */
    public func setUsePadding(usePadding: Bool) {
        this.usePadding = usePadding
    }

    /**
     * 获取填充字符
     * 
     * @return 当前填充字符
     */
    public func getPadChar() {
        return this.padChar
    }

    /**
     * 设置填充字符
     * 
     * @param padChar 新的填充字符（通常为 "0" 或空格）
     */
    public func setPadChar(padChar: String) {
        this.padChar = padChar
    }
}