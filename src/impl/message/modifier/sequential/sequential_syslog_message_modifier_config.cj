package syslog4cj.impl.message.modifier.sequential

import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifierConfig
import syslog4cj.constants.*

public class SequentialSyslogMessageModifierConfig <: AbstractSyslogMessageModifierConfig {
    protected var firstNumber = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_FIRST_NUMBER_DEFAULT
    protected var lastNumber = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_LAST_NUMBER_DEFAULT
    protected var padChar = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_PAD_CHAR_DEFAULT
    protected var usePadding = SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_USE_PADDING_DEFAULT

    public static func createDefault(): SequentialSyslogMessageModifierConfig{
        var modifierConfig = SequentialSyslogMessageModifierConfig()
        return modifierConfig
    }

    public init() {
        setPrefix(SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_PREFIX_DEFAULT)
        setSuffix(SYSLOG_SEQUENTIAL_MESSAGE_MODIFIER_SUFFIX_DEFAULT)
    }

    public func getLastNumberDigits() {
        return this.lastNumber.toString().size
    }

    public func getFirstNumber() {
        return this.firstNumber
    }

    public func setFirstNumber(firstNumber: Int64) {
        if (firstNumber < this.lastNumber) {
            this.firstNumber = firstNumber
        }
    }

    public func getLastNumber() {
        return this.lastNumber;
    }

    public func setLastNumber(lastNumber: Int64) {
        if (lastNumber > this.firstNumber) {
            this.lastNumber = lastNumber
        }
    }

    public func isUsePadding() {
        return this.usePadding
    }

    public func setUsePadding(usePadding: Bool) {
        this.usePadding = usePadding
    }

    public func getPadChar() {
        return this.padChar
    }

    public func setPadChar(padChar: String) {
        this.padChar = padChar
    }
}
