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
    protected var host = SYSLOG_HOST_DEFAULT
    protected var port = SYSLOG_PORT_DEFAULT

    protected var cacheHostAddress = CACHE_HOST_ADDRESS_DEFAULT

    protected var maxQueueSize = MAX_QUEUE_SIZE_DEFAULT

    public init() {
        //
    }

    public init(facility: Int64) {
        this.facility = facility
    }

    public init(facility: Int64, host: String) {
        this.facility = facility
        this.host = host
    }

    public init(host: String) {
        this.host = host
    }

    public init(facility: Int64, host: String, port: UInt16) {
        this.facility = facility
        this.host = host
        this.port = port
    }

    public init(host: String, port: UInt16) {
        this.host = host
        this.port = port
    }

    /**
     * 获取是否缓存主机地址
     * @return 是否缓存主机地址
     */
    public func isCacheHostAddress() {
        return this.cacheHostAddress
    }

    /**
     * 设置是否缓存主机地址
     * @param cacheHostAddress 是否缓存主机地址
     */
    public func setCacheHostAddress(cacheHostAddress: Bool) {
        this.cacheHostAddress = cacheHostAddress
    }

    /**
     * 获取主机地址
     * @return 主机地址
     */
    public func getHost() {
        return this.host
    }

    /**
     * 设置主机地址
     * @param host 主机地址
     */
    public func setHost(host: String) {
        this.host = host
    }

    /**
     * 获取端口号
     * @return 端口号
     */
    public func getPort() {
        return this.port
    }

    /**
     * 设置端口号
     * @param port 端口号
     */
    public func setPort(port: UInt16) {
        this.port = port
    }

    /**
     * 获取最大队列大小
     * @return 最大队列大小
     */
    public func getMaxQueueSize() {
        return maxQueueSize
    }

    /**
     * 设置最大队列大小
     * @param maxQueueSize 最大队列大小
     */
    public func setMaxQueueSize(maxQueueSize: Int64) {
        this.maxQueueSize = maxQueueSize
    }
}
