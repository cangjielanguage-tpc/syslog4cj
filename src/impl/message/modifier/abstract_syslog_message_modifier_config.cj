package syslog4cj.impl.message.modifier

import syslog4cj.common.SyslogMessageModifierConfigIF
import syslog4cj.constants.SYSLOG_MESSAGE_MODIFIER_PREFIX_DEFAULT
import syslog4cj.constants.SYSLOG_MESSAGE_MODIFIER_SUFFIX_DEFAULT

public abstract class AbstractSyslogMessageModifierConfig <: SyslogMessageModifierConfigIF {
    protected var prefix = SYSLOG_MESSAGE_MODIFIER_PREFIX_DEFAULT
    protected var suffix = SYSLOG_MESSAGE_MODIFIER_SUFFIX_DEFAULT

    public func getPrefix() {
        return this.prefix
    }

    public func getSuffix() {
        return this.suffix
    }

    public func setPrefix(prefix: String) {
        this.prefix = prefix
    }

    public func setSuffix(suffix: String) {
        this.suffix = suffix
    }
}
