package syslog4cj.impl.message.modifier.sequential

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.constants.*
import std.sync.ReentrantMutex

/**
 * 顺序号日志消息修饰器\n
 * 为每条日志消息添加唯一递增的顺序号，支持按日志级别独立计数，
 * 可配置序号范围、填充规则和前后缀格式。
 */
public class SequentialSyslogMessageModifier <: SyslogMessageModifierIF {
    /**
     * 修饰器配置（可为空）
     */
    protected var config: ?SequentialSyslogMessageModifierConfig = None
    
    /**
     * 线程安全互斥锁
     */
    protected let lock = ReentrantMutex()
    
    /**
     * 当前序号数组（按日志级别独立计数）
     * <p>
     * 数组索引对应日志级别（从 LEVEL_EMERG 到 LEVEL_DEBUG）
     */
    protected var currentSequence = Array<Int64>(LEVEL_DEBUG + 1, repeat: 0)

    /**
     * 创建使用默认配置的修饰器
     */
    public static func createDefault() {
        var modifier = SequentialSyslogMessageModifier(SequentialSyslogMessageModifierConfig.createDefault())
        return modifier
    }

    /**
     * 使用指定配置创建修饰器
     * 
     * @param config 顺序号生成配置
     */
    public init(config: SequentialSyslogMessageModifierConfig) {
        this.config = config

        // 为每个日志级别初始化起始序号
        for (i in 0..(LEVEL_DEBUG + 1)) {
            this.currentSequence[i] = config.getFirstNumber()
        }
    }

    /**
     * 对序号进行填充处理（达到固定位数）
     * 
     * @param number 原始序号值
     * @return 填充后的字符串（如 "00123"）
     */
    protected func pad(number: Int64) {
        return number
            .toString()
            .padStart(this.config.getOrThrow().getLastNumberDigits(), padding: this.config.getOrThrow().getPadChar())
    }

    /**
     * 设置指定日志级别的下一个序号
     * 
     * @param level 日志级别
     * @param nextSequence 要设置的序号值
     * 
     * @note 序号必须在配置的范围内
     */
    public func setNextSequence(level: Int64, nextSequence: Int64) {
        if (nextSequence >= this.config.getOrThrow().getFirstNumber() && nextSequence <
            this.config.getOrThrow().getLastNumber()) {
            synchronized(lock) {
                this.currentSequence[level] = nextSequence
            }
        }
    }

    /**
     * 获取下一个序号（线程安全）
     * 
     * @param level 日志级别
     * @return 格式化后的序号字符串
     */
    protected func nextSequence(level: Int64) {
        var sequence = -1

        // 加锁确保原子操作
        synchronized(lock) {
            sequence = this.currentSequence[level]

            // 序号达到上限时重置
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

    /**
     * 获取当前配置
     * 
     * @return 配置实例（可能为空）
     */
    public func getConfig() {
        return this.config
    }

    /**
     * 修改日志消息：附加顺序号
     * 
     * @param syslog Syslog实例
     * @param facility 设施类型
     * @param level 日志级别
     * @param message 原始日志消息
     * @return 附加顺序号后的消息（格式：原始消息 + 前缀 + 序号 + 后缀）
     */
    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        var buffer = StringBuilder(message)

        buffer.append(this.config.getOrThrow().getPrefix())
        buffer.append(nextSequence(level))
        buffer.append(this.config.getOrThrow().getSuffix())

        return buffer.toString();
    }

    /**
     * 消息验证（始终通过）
     * 
     * @param message 待验证消息
     * @return 总是返回 true
     */
    public func verify(message: String) {
        return true
    }
}
