package syslog4cj.impl.message.modifier.escape

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF

/**
 * HTML 实体转义的 Syslog 消息修饰器\n
 * 对日志消息进行 HTML 实体编码，防止在 Web 界面显示日志时触发 XSS 攻击。
 * 适用于将 Syslog 日志输出到 Web 控制台或 HTML 报表的场景。
 */
public class HTMLEntityEscapeSyslogMessageModifier <: SyslogMessageModifierIF {
    /**
     * 创建默认修饰器实例
     * 
     * @return 预配置的 HTML 转义修饰器
     */
    public static func createDefault(): SyslogMessageModifierIF {
        return HTMLEntityEscapeSyslogMessageModifier()
    }

    /**
     * 对日志消息进行 HTML 实体转义
     * 
     * @param syslog Syslog 实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 转义后的安全消息
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String): String {
        if (!message.isEmpty() && !message.trimAscii().isEmpty()) {
            var escapedMessage: String = escapeHtml(message)
            return escapedMessage
        }
        return message
    }

    /**
     * 消息验证（始终通过）
     * 
     * @param message 待验证消息
     * @return 总是返回 true
     */
    public override func verify(message: String): Bool {
        return true
    }

    /**
     * HTML 实体转义核心方法
     * 转义规则：\n
     * <ul>
     *   <li>{@code <} → {@code &lt;}</li>
     *   <li>{@code >} → {@code &gt;}</li>
     *   <li>{@code "} → {@code &quot;}</li>
     *   <li>{@code '} → {@code &#39;}</li>
     *   <li>{@code &} → {@code &amp;}</li>
     *   <li>ASCII 控制字符 → 移除</li>
     *   <li>非 ASCII 可打印字符 → 转为数字实体（如 {@code &#20320;}）</li>
     * </ul>
     * 
     * @param message 原始字符串
     * @return HTML 转义后的安全字符串
     */
    public static func escapeHtml(message: String): String {
        var b = StringBuilder(message.size)
        for (ch in message.toRuneArray()) {
            if (ch == r'<') {
                b.append("&lt;")
            } else if (ch == r'>') {
                b.append("&gt;")
            } else if (ch == r'"') {
                b.append("&quot;")
            } else if (ch == r'\'') {
                b.append("&#39;")
            } else if (ch == r'&') {
                b.append("&amp;")
            } else if (ch >= r' ' && ch <= r'~') {
                b.append(ch)
            } else if (ch.isAsciiWhiteSpace()) {
                b.append("&#")
                b.append(UInt32(ch))
                b.append(";")
            } else if (ch.isAsciiControl()) {
                
            } else {
                b.append("&#")
                b.append(UInt32(ch))
                b.append(";")
            }
        }
        return b.toString()
    }

}
