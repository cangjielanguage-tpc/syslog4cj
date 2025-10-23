package syslog4cj.impl.multiple

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogMessageIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.constants.*
import syslog4cj.Syslog
import std.time.DateTime

/**
 * 多协议 Syslog 聚合实现类\n
 * 将日志消息同时发送到多个配置的 Syslog 协议，
 * 实现日志的多路分发和高可用保障。
 */
public class MultipleSyslog <: SyslogIF {
    /**
     * 当前聚合器使用的协议标识
     */
    protected var syslogProtocol = ""
    
    /**
     * 多协议配置管理器
     */
    protected var multipleSyslogConfig: MultipleSyslogConfig = MultipleSyslogConfig()

    /**
     * 初始化多协议 Syslog 实例
     * 
     * @param protocol 聚合器自身的协议标识
     * @param config 多协议配置（必须为 MultipleSyslogConfig 类型）
     * @throws SyslogRuntimeException 配置类型不匹配时抛出
     */
    public override func initialize(protocol: String, config: SyslogConfigIF) {
        this.syslogProtocol = protocol

        // 验证配置类型
        this.multipleSyslogConfig = (config as MultipleSyslogConfig).getOrThrow {
            SyslogRuntimeException("config must be of type MultipleSyslogConfig")
        }
    }

    /**
     * 获取当前配置
     * 
     * @return 多协议配置实例
     */
    public override func getConfig() {
        return this.multipleSyslogConfig
    }

    // 以下是各日志级别的快捷方法（转发到 log() 方法）

    /**
     * 记录调试级别日志（DEBUG）
     */
    public override func debug(message: String) {
        log(LEVEL_DEBUG, message)
    }

    /**
     * 记录调试级别日志（DEBUG）
     */
    public override func debug(message: SyslogMessageIF) {
        log(LEVEL_DEBUG, message)
    }

    /**
     * 记录关键级别日志（CRITICAL）
     */
    public override func critical(message: String) {
        log(LEVEL_CRITICAL, message)
    }

    /**
     * 记录关键级别日志（CRITICAL）
     */
    public override func critical(message: SyslogMessageIF) {
        log(LEVEL_CRITICAL, message)
    }

    /**
     * 记录错误级别日志（ERROR）
     */
    public override func error(message: String) {
        log(LEVEL_ERROR, message)
    }

    /**
     * 记录错误级别日志（ERROR）
     */
    public override func error(message: SyslogMessageIF) {
        log(LEVEL_ERROR, message)
    }

    /**
     * 记录警报级别日志（ALERT）
     */
    public override func alert(message: String) {
        log(LEVEL_ALERT, message)
    }

    /**
     * 记录警报级别日志（ALERT）
     */
    public override func alert(message: SyslogMessageIF) {
        log(LEVEL_ALERT, message)
    }

    /**
     * 记录通知级别日志（NOTICE）
     */
    public override func notice(message: String) {
        log(LEVEL_NOTICE, message)
    }

    /**
     * 记录通知级别日志（NOTICE）
     */
    public override func notice(message: SyslogMessageIF) {
        log(LEVEL_NOTICE, message)
    }

    /**
     * 记录紧急级别日志（EMERGENCY）
     */
    public override func emergency(message: String) {
        log(LEVEL_EMERGENCY, message)
    }

    /**
     * 记录紧急级别日志（EMERGENCY）
     */
    public override func emergency(message: SyslogMessageIF) {
        log(LEVEL_EMERGENCY, message)
    }

    /**
     * 记录信息级别日志（INFO）
     */
    public override func info(message: String) {
        log(LEVEL_INFO, message)
    }

    /**
     * 记录信息级别日志（INFO）
     */
    public override func info(message: SyslogMessageIF) {
        log(LEVEL_INFO, message)
    }

    /**
     * 记录警告级别日志（WARN）
     */
    public override func warn(message: String) {
        log(LEVEL_WARN, message)
    }

    /**
     * 记录警告级别日志（WARN）
     */
    public override func warn(message: SyslogMessageIF) {
        log(LEVEL_WARN, message)
    }

    /**
     * 发送日志消息到所有配置的协议
     * 
     * @param level 日志级别
     * @param message 日志消息字符串
     */
    public override func log(level: Int64, message: String) {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.log(level, message)
        }
    }

    /**
     * 发送结构化日志消息到所有配置的协议
     * 
     * @param level 日志级别
     * @param message 结构化日志消息对象
     */
    public override func log(level: Int64, message: SyslogMessageIF) {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.log(level, message)
        }
    }

    /**
     * 刷新所有协议的消息缓冲区
     */
    public override func flush() {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.flush()
        }
    }

    /**
     * 关闭所有协议的连接
     */
    public override func shutdown() {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.shutdown()
        }
    }

    /**
     * 积压日志处理（空实现）
     */
    public override func backLog(_: Int64, _: String, _: Exception) {
        // MultipleSyslog is an aggregator backLog state will be handled by individual Syslog protocols
    }

    /**
     * 积压日志处理（空实现）
     */
    public override func backLog(_: Int64, _: String, _: String) {
        // 由各协议自行处理
    }

    // 以下方法不支持（聚合器级别不可配置）

    /**
     * 设置消息处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setMessageProcessor(_: SyslogMessageProcessorIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 获取消息处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func getMessageProcessor() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置结构化消息处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setStructuredMessageProcessor(_: SyslogMessageProcessorIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 获取结构化消息处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func getStructuredMessageProcessor() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 获取当前协议标识
     * 
     * @return 初始化时设置的协议标识
     */
    public override func getProtocol() {
        return this.syslogProtocol
    }

    /**
     * 发送带时间戳的日志（空实现）
     * 
     * @note 由各协议自行实现时间戳处理
     */
    public override func log(_: Int64, _: String, _: DateTime) {
        // 由各协议自行实现
    }

    /**
     * 发送带时间戳的结构化日志（空实现）
     * 
     * @note 由各协议自行实现时间戳处理
     */
    public override func log(_: Int64, _: SyslogMessageIF, _: DateTime) {
        // 由各协议自行实现
    }
}