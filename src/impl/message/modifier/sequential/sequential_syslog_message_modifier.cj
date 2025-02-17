package syslog4cj.impl.message.modifier.sequential

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.constants.*
import std.sync.ReentrantMutex

public class SequentialSyslogMessageModifier <: SyslogMessageModifierIF {
    protected var config: ?SequentialSyslogMessageModifierConfig = None
    protected let lock = ReentrantMutex()

    protected var currentSequence = Array<Int64>(LEVEL_DEBUG + 1, repeat: 0)

    public static func createDefault() {
        var modifier = SequentialSyslogMessageModifier(SequentialSyslogMessageModifierConfig.createDefault())
        return modifier
    }

    public init(config: SequentialSyslogMessageModifierConfig) {
        this.config = config

        for (i in 0..(LEVEL_DEBUG + 1)) {
            this.currentSequence[i] = config.getFirstNumber()
        }
    }

    protected func pad(number: Int64) {
        var buffer = StringBuilder(number.toString())
        while (buffer.size < this.config.getOrThrow().getLastNumberDigits()) {
            buffer.append(0, this.config.getOrThrow().getPadChar())
        }

        return buffer.toString()
    }

    public func setNextSequence(level: Int64, nextSequence: Int64) {
        if (nextSequence >= this.config.getOrThrow().getFirstNumber() && nextSequence < this.config.getOrThrow().getLastNumber()) {
            synchronized (lock) {
                this.currentSequence[level] = nextSequence
            }
        }
    }

    protected func nextSequence(level: Int64) {
        var sequence = -1

        synchronized (lock) {
            sequence = this.currentSequence[level]

            if (this.currentSequence[level] >= this.config.getOrThrow().getLastNumber()) {
                this.currentSequence[level] = this.config.getOrThrow().getFirstNumber()

            } else {
                this.currentSequence[level]++
            }
        }

        var _sequence = ""

        if (this.config.getOrThrow().isUsePadding()) {
            _sequence = pad(sequence)

        } else {
            _sequence = sequence.toString()
        }

        return _sequence
    }

    public func getConfig() {
        return this.config
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        var buffer = StringBuilder(message)

        buffer.append(this.config.getOrThrow().getPrefix())
        buffer.append(nextSequence(level))
        buffer.append(this.config.getOrThrow().getSuffix())

        return buffer.toString();
    }

    public func verify(message: String) {
        return true
    }
}
