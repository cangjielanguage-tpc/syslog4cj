package syslog4cj.impl.multiple

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.*
import std.collection.ArrayList

/**
 * 多协议 Syslog 配置管理器\n
 * 用于聚合管理多个 Syslog 协议的配置，
 * 本身不实现具体协议配置，仅作为协议容器使用。
 */
public class MultipleSyslogConfig <: SyslogConfigIF {
    /**
     * 协议名称列表（如 "UDP", "TCP", "TLS"）
     */
    protected let syslogProtocols: ArrayList<String>

    /**
     * 创建空协议列表的配置
     */
    public init() {
        this.syslogProtocols = ArrayList()
    }

    /**
     * 使用初始协议列表创建配置
     * 
     * @param protocols 初始协议名称数组
     */
    public init(protocols: Array<String>) {
        this.syslogProtocols = ArrayList(protocols)
    }

    /**
     * 创建对应的 MultipleSyslog 实例
     * 
     * @return 多协议 Syslog 实例
     */
    public override func createNewInstance(): SyslogIF {
        return MultipleSyslog()
    }

    /**
     * 获取当前协议列表
     * 
     * @return 协议名称列表
     */
    public func getProtocols() {
        return this.syslogProtocols
    }

    /**
     * 添加协议到列表末尾
     * 
     * @param protocol 协议名称
     */
    public func addProtocol(protocol: String) {
        this.syslogProtocols.append(protocol)
    }

    /**
     * 在指定位置插入协议
     * 
     * @param index 插入位置索引
     * @param protocol 协议名称
     */
    public func insertProtocol(index: Int64, protocol: String) {
        this.syslogProtocols.insert(index, protocol)
    }

    /**
     * 移除指定协议
     * 
     * @param protocol 要移除的协议名称
     */
    public func removeProtocol(protocol: String) {
        this.syslogProtocols.removeIf({p => p == protocol})
    }

    /**
     * 清空协议列表
     */
    public func removeAllProtocols() {
        this.syslogProtocols.clear()
    }

    // 以下方法均抛出异常，因为多协议配置器不直接支持具体配置

    /**
     * 添加积压日志处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func addBackLogHandler(_: SyslogBackLogHandlerIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 添加消息修饰器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func addMessageModifier(_: SyslogMessageModifierIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 获取设施类型（返回默认值）
     * 
     * @return 默认设施类型
     */
    public override func getFacility() {
        return SYSLOG_FACILITY_DEFAULT
    }

    /**
     * 获取主机地址（返回默认值）
     * 
     * @return 默认主机地址
     */
    public override func getHost() {
        return SYSLOG_HOST_DEFAULT
    }

    /**
     * 获取标识符（返回空字符串）
     * 
     * @return 空字符串
     */
    public override func getIdent() {
        return ""
    }

    /**
     * 获取本地名称（返回空值）
     * 
     * @return None
     */
    public override func getLocalName() {
        return None<String>
    }

    /**
     * 获取端口号（返回默认值）
     * 
     * @return 默认端口号
     */
    public override func getPort() {
        return SYSLOG_PORT_DEFAULT
    }

    /**
     * 插入积压日志处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func insertBackLogHandler(_: Int64, _: SyslogBackLogHandlerIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 插入消息修饰器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func insertMessageModifier(_: Int64, _: SyslogMessageModifierIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 检查是否在修饰器中包含标识符（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isIncludeIdentInMessageModifier() {
        return INCLUDE_IDENT_IN_MESSAGE_MODIFIER_DEFAULT
    }

    /**
     * 检查是否发送本地名称（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isSendLocalName() {
        return SEND_LOCAL_NAME_DEFAULT
    }

    /**
     * 检查是否发送本地时间戳（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isSendLocalTimestamp() {
        return SEND_LOCAL_TIMESTAMP_DEFAULT
    }

    /**
     * 检查初始化失败时是否抛出异常（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isThrowExceptionOnInitialize() {
        return THROW_EXCEPTION_ON_INITIALIZE_DEFAULT
    }

    /**
     * 检查发送失败时是否抛出异常（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isThrowExceptionOnWrite() {
        return THROW_EXCEPTION_ON_WRITE_DEFAULT
    }

    /**
     * 移除所有积压日志处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func removeAllBackLogHandlers() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 移除所有消息修饰器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func removeAllMessageModifiers() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 移除指定积压日志处理器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func removeBackLogHandler(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 移除指定消息修饰器（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func removeMessageModifier(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置设施类型（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setFacility(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置设施类型（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setFacility(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置主机地址（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setHost(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置标识符（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setIdent(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置本地名称（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setLocalName(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置是否在修饰器中包含标识符（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setIncludeIdentInMessageModifier(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置端口号（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setPort(_: UInt16) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置是否发送本地名称（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setSendLocalName(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置是否发送本地时间戳（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setSendLocalTimestamp(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置初始化失败时是否抛出异常（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setThrowExceptionOnInitialize(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 设置发送失败时是否抛出异常（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setThrowExceptionOnWrite(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 获取最大消息长度（返回默认值）
     * 
     * @return 默认最大消息长度
     */
    public override func getMaxMessageLength() {
        return MAX_MESSAGE_LENGTH_DEFAULT
    }

    /**
     * 设置最大消息长度（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setMaxMessageLength(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 检查是否截断消息（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isTruncateMessage() {
        return TRUNCATE_MESSAGE_DEFAULT
    }

    /**
     * 设置是否截断消息（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setTruncateMessage(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    /**
     * 检查是否使用结构化数据（返回默认值）
     * 
     * @return 默认配置值
     */
    public override func isUseStructuredData() {
        return USE_STRUCTURED_DATA_DEFAULT
    }

    /**
     * 设置是否使用结构化数据（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setUseStructuredData(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }
}