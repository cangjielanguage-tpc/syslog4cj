package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.constants.SYSLOG_HOST_DEFAULT
import syslog4cj.constants.SYSLOG_PORT_DEFAULT
import syslog4cj.constants.CACHE_HOST_ADDRESS_DEFAULT
import syslog4cj.constants.MAX_QUEUE_SIZE_DEFAULT

/**
 * 抽象的网络Syslog配置类
 */
public abstract class AbstractNetSyslogConfig <: AbstractSyslogConfig & AbstractNetSyslogConfigIF {
    /**
     * 目标主机地址（默认：localhost）
     */
    protected var host = SYSLOG_HOST_DEFAULT
    
    /**
     * 目标端口号（默认：514）
     */
    protected var port = SYSLOG_PORT_DEFAULT
    
    /**
     * 是否缓存主机地址解析结果（默认：true）
     */
    protected var cacheHostAddress = CACHE_HOST_ADDRESS_DEFAULT
    
    /**
     * 最大队列大小（默认：-1，表示无限制）
     */
    protected var maxQueueSize = MAX_QUEUE_SIZE_DEFAULT

    /**
     * 创建默认配置
     */
    public init() {
        //
    }

    /**
     * 使用指定设施类型创建配置
     * 
     * @param facility Syslog 设施类型
     */
    public init(facility: Int64) {
        this.facility = facility
    }

    /**
     * 使用设施类型和主机地址创建配置
     * 
     * @param facility Syslog 设施类型
     * @param host 目标主机地址
     */
    public init(facility: Int64, host: String) {
        this.facility = facility
        this.host = host
    }

    /**
     * 使用主机地址创建配置
     * 
     * @param host 目标主机地址
     */
    public init(host: String) {
        this.host = host
    }

    /**
     * 使用完整网络参数创建配置
     * 
     * @param facility Syslog 设施类型
     * @param host 目标主机地址
     * @param port 目标端口号
     */
    public init(facility: Int64, host: String, port: UInt16) {
        this.facility = facility
        this.host = host
        this.port = port
    }

    /**
     * 使用主机地址和端口号创建配置
     * 
     * @param host 目标主机地址
     * @param port 目标端口号
     */
    public init(host: String, port: UInt16) {
        this.host = host
        this.port = port
    }

    /**
     * 检查是否启用主机地址缓存
     * 
     * @return true=启用DNS解析结果缓存
     */
    public func isCacheHostAddress() {
        return this.cacheHostAddress
    }

    /**
     * 设置是否启用主机地址缓存
     * 
     * @param cacheHostAddress true=启用DNS解析结果缓存
     */
    public func setCacheHostAddress(cacheHostAddress: Bool) {
        this.cacheHostAddress = cacheHostAddress
    }

    /**
     * 获取目标主机地址
     * 
     * @return 主机地址（IP或域名）
     */
    public func getHost() {
        return this.host
    }

    /**
     * 设置目标主机地址
     * 
     * @param host 主机地址（IP或域名）
     */
    public func setHost(host: String) {
        this.host = host
    }

    /**
     * 获取目标端口号
     * 
     * @return 端口号
     */
    public func getPort() {
        return this.port
    }

    /**
     * 设置目标端口号
     * 
     * @param port 端口号
     */
    public func setPort(port: UInt16) {
        this.port = port
    }

    /**
     * 获取最大队列大小
     * 
     * @return 最大队列大小（-1表示无限制）
     */
    public func getMaxQueueSize() {
        return maxQueueSize
    }

    /**
     * 设置最大队列大小
     * 
     * @param maxQueueSize 最大队列大小（-1=无限制，0=禁用队列，>0=固定大小队列）
     */
    public func setMaxQueueSize(maxQueueSize: Int64) {
        this.maxQueueSize = maxQueueSize
    }
}
