package syslog4cj.impl.message.modifier

import syslog4cj.common.SyslogMessageModifierConfigIF
import syslog4cj.constants.SYSLOG_MESSAGE_MODIFIER_PREFIX_DEFAULT
import syslog4cj.constants.SYSLOG_MESSAGE_MODIFIER_SUFFIX_DEFAULT

/**
 * Syslog 消息修饰器配置的抽象基类\n
 * 提供修饰器前后缀的通用配置支持，
 * 所有具体修饰器配置类应继承此类。
 */
public abstract class AbstractSyslogMessageModifierConfig <: SyslogMessageModifierConfigIF {
    /**
     * 修饰器前缀（默认为 {@link #SYSLOG_MESSAGE_MODIFIER_PREFIX_DEFAULT}）
     */
    protected var prefix = SYSLOG_MESSAGE_MODIFIER_PREFIX_DEFAULT
    
    /**
     * 修饰器后缀（默认为 {@link #SYSLOG_MESSAGE_MODIFIER_SUFFIX_DEFAULT}）
     */
    protected var suffix = SYSLOG_MESSAGE_MODIFIER_SUFFIX_DEFAULT

    /**
     * 获取当前配置的前缀
     * 
     * @return 前缀字符串
     */
    public func getPrefix() {
        return this.prefix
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
     * 设置新的前缀
     * 
     * @param prefix 新的前缀字符串
     */
    public func setPrefix(prefix: String) {
        this.prefix = prefix
    }

    /**
     * 设置新的后缀
     * 
     * @param suffix 新的后缀字符串
     */
    public func setSuffix(suffix: String) {
        this.suffix = suffix
    }
}
