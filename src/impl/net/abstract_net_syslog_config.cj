package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.constants.SYSLOG_HOST_DEFAULT
import syslog4cj.constants.SYSLOG_PORT_DEFAULT
import syslog4cj.constants.CACHE_HOST_ADDRESS_DEFAULT
import syslog4cj.constants.MAX_QUEUE_SIZE_DEFAULT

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

    public func isCacheHostAddress() {
        return this.cacheHostAddress
    }

    public func setCacheHostAddress(cacheHostAddress: Bool) {
        this.cacheHostAddress = cacheHostAddress
    }

    public func getHost() {
        return this.host
    }

    public func setHost(host: String) {
        this.host = host
    }

    public func getPort() {
        return this.port
    }

    public func setPort(port: UInt16) {
        this.port = port
    }

    public func getMaxQueueSize() {
        return maxQueueSize
    }

    public func setMaxQueueSize(maxQueueSize: Int64) {
        this.maxQueueSize = maxQueueSize
    }
}
