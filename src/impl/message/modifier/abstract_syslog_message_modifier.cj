package syslog4cj.impl.message.modifier

import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogMessageModifierConfigIF

public abstract class AbstractSyslogMessageModifier <: SyslogMessageModifierIF {
    protected var messageModifierConfig: SyslogMessageModifierConfigIF

    public init(messageModifierConfig: SyslogMessageModifierConfigIF) {
        this.messageModifierConfig = messageModifierConfig
    }

    public static func parseModifier(message: String, prefix: String, suffix: String) {
        var messageAndModifier = Array<String>()

        if (message.trimAscii().isEmpty()) {
            return messageAndModifier
        }

        let _prefix = if (prefix.isEmpty()) {
            " "
        } else {
            prefix
        }

        if (suffix.isEmpty()) {
            if (let Some(pi) <- message.lastIndexOf(prefix)) {
                messageAndModifier = [message[0..pi], message[pi + _prefix.size..]]
            }
        } else {
            if (let Some(si) <- message.lastIndexOf(suffix)) {
                if (let Some(pi) <- message.lastIndexOf(prefix, si)) {
                    messageAndModifier = [message[0..pi], message[pi + _prefix.size..si]]
                }
            }
        }

        return messageAndModifier
    }

    public func parseInlineModifier(message: String) {
        return parseModifier(
            message,
            this.messageModifierConfig.getPrefix(),
            this.messageModifierConfig.getSuffix()
        )
    }

    protected func verify(message: String, modifier: String): Bool

    public func verify(message: String): Bool {
        let messageAndModifier = parseInlineModifier(message)
        if (messageAndModifier.size != 2) {
            return false
        }
        return verify(messageAndModifier[0], messageAndModifier[1])
    }
}
