package syslog4cj.server.impl.net

import syslog4cj.constants.SYSLOG_BUFFER_SIZE
import syslog4cj.server.common.SyslogServerIF
import std.reflect.ClassTypeInfo
import std.reflect.TypeInfo

public class UDPNetSyslogServerConfig <: AbstractNetSyslogServerConfig {
    private var maxMessageSize = SYSLOG_BUFFER_SIZE

    public init() {
    }

    public init(port: UInt16) {
        this.port = port
    }

    public UDPNetSyslogServerConfig(host: String) {
        this.host = host
    }

    public init(host: String, port: UInt16) {
        this.host = host
        this.port = port
    }

    public init(host: String, port: UInt16, maxMessageSize: Int64) {
        this.host = host
        this.port = port
        this.maxMessageSize = maxMessageSize
    }

    public func getMaxMessageSize() {
        return maxMessageSize
    }

    public func setMaxMessageSize(maxMessageSize: Int64) {
        this.maxMessageSize = maxMessageSize
    }

    // public func getSyslogServerClass(): ClassTypeInfo {
    //     return TypeInfo.of(this)
    // }

    /**
     * 创建 syslog server 实例
     * @return syslog server 实例
     */
    public func createSyslogServer(): SyslogServerIF {
        return UDPNetSyslogServer()
    }
}
