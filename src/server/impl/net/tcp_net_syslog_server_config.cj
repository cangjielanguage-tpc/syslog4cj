package syslog4cj.server.impl.net

import syslog4cj.constants.*
import syslog4cj.server.common.SyslogServerIF
import std.reflect.ClassTypeInfo
import std.reflect.TypeInfo

public open class TCPNetSyslogServerConfig <: AbstractNetSyslogServerConfig & TCPNetSyslogServerConfigIF {
    protected var timeout = 0;
    protected var backlog = 0;
    protected var maxActiveSockets = TCP_MAX_ACTIVE_SOCKETS_DEFAULT
    protected var maxActiveSocketsBehavior: Byte = TCP_MAX_ACTIVE_SOCKETS_BEHAVIOR_DEFAULT

    public init() {
        //
    }

    public init(port: UInt16) {
        this.port = port
    }

    public init(port: UInt16, backlog: Int64) {
        this.port = port
        this.backlog = backlog
    }

    public init(host: String) {
        this.host = host
    }

    public init(host: String, port: UInt16) {
        this.host = host
        this.port = port
    }

    public init(host: String, port: UInt16, backlog: Int64) {
        this.host = host
        this.port = port
        this.backlog = backlog
    }

    // public open func getSyslogServerClass(): ClassTypeInfo {
    //     return TypeInfo.of(this)
    // }
    
    /**
     * 创建 syslog server 实例
     * @return syslog server 实例
     */
    public open func createSyslogServer(): SyslogServerIF {
        return TCPNetSyslogServer()
    }


    public func getTimeout() {
        return timeout
    }

    public func setTimeout(timeout: Int64) {
        this.timeout = timeout
    }

    public func getBacklog() {
        return this.backlog
    }

    public func setBacklog(backlog: Int64) {
        this.backlog = backlog
    }

    public func getMaxActiveSockets(): Int64 {
        return maxActiveSockets
    }

    public func setMaxActiveSockets(maxActiveSockets: Int64) {
        this.maxActiveSockets = maxActiveSockets
    }

    public func getMaxActiveSocketsBehavior() {
        return maxActiveSocketsBehavior
    }

    public func setMaxActiveSocketsBehavior(maxActiveSocketsBehavior: Byte) {
        this.maxActiveSocketsBehavior = maxActiveSocketsBehavior
    }
}
