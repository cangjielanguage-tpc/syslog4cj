package syslog4cj.impl.message.modifier

import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogMessageModifierConfigIF

/**
 * Syslog 消息修饰器的抽象基类
 * <p>
 * 提供修饰器配置管理和消息解析的通用实现，
 * 具体修饰器应继承此类并实现核心修改逻辑。
 */
public abstract class AbstractSyslogMessageModifier <: SyslogMessageModifierIF {
    /**
     * 修饰器配置实例
     */
    protected var messageModifierConfig: SyslogMessageModifierConfigIF

    /**
     * 使用指定配置创建修饰器
     * 
     * @param messageModifierConfig 修饰器配置
     */
    public init(messageModifierConfig: SyslogMessageModifierConfigIF) {
        this.messageModifierConfig = messageModifierConfig
    }

    /**
     * 解析消息中的修饰内容\n
     * 从已修饰的消息中提取原始消息和修饰内容，
     * 基于配置的前后缀定位修饰内容位置。
     * 
     * @param message 已修饰的完整消息
     * @param prefix 修饰内容前缀
     * @param suffix 修饰内容后缀
     * @return 二元组数组：[原始消息, 修饰内容]（若解析失败返回空数组）
     */
    public static func parseModifier(message: String, prefix: String, suffix: String) {
        var messageAndModifier = Array<String>()

        // 空消息直接返回
        if (message.trimAscii().isEmpty()) {
            return messageAndModifier
        }

        // 处理空前缀情况（使用空格代替）
        let _prefix = if (prefix.isEmpty()) {
            " "
        } else {
            prefix
        }

        // 后缀为空时的解析逻辑
        if (suffix.isEmpty()) {
            // 查找最后一个前缀位置
            if (let Some(pi) <- message.lastIndexOf(prefix)) {
                messageAndModifier = [message[0..pi], message[pi + _prefix.size..]]
            }
        } else {
            if (let Some(si) <- message.lastIndexOf(suffix)) {
                if (let Some(pi) <- message.lastIndexOf(prefix)) {
                    messageAndModifier = [message[0..pi], message[pi + _prefix.size..si]]
                }
            }
        }
        return messageAndModifier
    }

    /**
     * 使用当前配置解析消息中的修饰内容
     * 
     * @param message 已修饰的完整消息
     * @return 二元组数组：[原始消息, 修饰内容]
     */
    public func parseInlineModifier(message: String) {
        return parseModifier(
            message,
            this.messageModifierConfig.getPrefix(),
            this.messageModifierConfig.getSuffix()
        )
    }

    /**
     * 验证消息修饰内容的抽象方法（需子类实现）
     * 
     * @param message 原始消息
     * @param modifier 修饰内容
     * @return 验证结果（true=有效）
     */
    protected func verify(message: String, modifier: String): Bool

    /**
     * 验证完整消息的修饰内容
     * 
     * @param message 已修饰的完整消息
     * @return 验证结果（true=修饰内容有效）
     */
    public func verify(message: String): Bool {
        // 解析消息为[原始消息, 修饰内容]
        let messageAndModifier = parseInlineModifier(message)
        
        // 解析失败（未找到修饰内容）
        if (messageAndModifier.size != 2) {
            return false
        }
        
        // 调用子类实现的验证逻辑
        return verify(messageAndModifier[0], messageAndModifier[1])
    }
}
