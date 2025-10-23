package syslog4cj.server.impl.net

import syslog4cj.constants.*
import syslog4cj.server.common.SyslogServerIF
import std.reflect.ClassTypeInfo
import std.reflect.TypeInfo

/**
 * TCP 网络 Syslog 服务器配置实现类
 */
public open class TCPNetSyslogServerConfig <: AbstractNetSyslogServerConfig & TCPNetSyslogServerConfigIF {
    /**
     * 连接超时时间（毫秒）
     */
    protected var timeout = 0;
    
    /**
     * 连接队列大小
     */
    protected var backlog = 0;
    
    /**
     * 最大活动连接数
     */
    protected var maxActiveSockets = TCP_MAX_ACTIVE_SOCKETS_DEFAULT
    
    /**
     * 连接数超限处理策略
     */
    protected var maxActiveSocketsBehavior: Byte = TCP_MAX_ACTIVE_SOCKETS_BEHAVIOR_DEFAULT

    /**
     * 创建默认配置
     */
    public init() {
        //
    }

    /**
     * 创建指定端口的配置
     * 
     * @param port 监听端口
     */
    public init(port: UInt16) {
        this.port = port
    }

    /**
     * 创建指定端口和队列大小的配置
     * 
     * @param port 监听端口
     * @param backlog 连接队列大小
     */
    public init(port: UInt16, backlog: Int64) {
        this.port = port
        this.backlog = backlog
    }

    /**
     * 创建指定主机的配置
     * 
     * @param host 监听主机地址
     */
    public init(host: String) {
        this.host = host
    }

    /**
     * 创建指定主机和端口的配置
     * 
     * @param host 监听主机地址
     * @param port 监听端口
     */
    public init(host: String, port: UInt16) {
        this.host = host
        this.port = port
    }

    /**
     * 创建完整配置
     * 
     * @param host 监听主机地址
     * @param port 监听端口
     * @param backlog 连接队列大小
     */
    public init(host: String, port: UInt16, backlog: Int64) {
        this.host = host
        this.port = port
        this.backlog = backlog
    }
    
    /**
     * 创建 syslog server 实例
     * @return syslog server 实例
     */
    public open func createSyslogServer(): SyslogServerIF {
        return TCPNetSyslogServer()
    }

    /**
     * 获取连接超时时间
     * 
     * @return 超时时间
     */
    public func getTimeout() {
        return timeout
    }

    /**
     * 设置连接超时时间（毫秒）
     * 
     * @param timeout 新的超时时间
     */
    public func setTimeout(timeout: Int64) {
        this.timeout = timeout
    }

    /**
     * 获取连接队列大小
     * 
     * @return 等待连接队列的最大长度
     */
    public func getBacklog() {
        return this.backlog
    }

    /**
     * 设置连接队列大小
     * 
     * @param backlog 新的队列长度
     */
    public func setBacklog(backlog: Int64) {
        this.backlog = backlog
    }

    /**
     * 获取最大活动连接数
     * 
     * @return 允许的最大并发连接数
     */
    public func getMaxActiveSockets(): Int64 {
        return maxActiveSockets
    }

    /**
     * 设置最大活动连接数
     * 
     * @param maxActiveSockets 新的最大连接数
     */
    public func setMaxActiveSockets(maxActiveSockets: Int64) {
        this.maxActiveSockets = maxActiveSockets
    }

    /**
     * 获取连接数超限处理策略
     * 
     * @return 当前处理策略代码
     */
    public func getMaxActiveSocketsBehavior() {
        return maxActiveSocketsBehavior
    }

    /**
     * 设置连接数超限处理策略
     * 
     * @param maxActiveSocketsBehavior 新的处理策略代码
     */
    public func setMaxActiveSocketsBehavior(maxActiveSocketsBehavior: Byte) {
        this.maxActiveSocketsBehavior = maxActiveSocketsBehavior
    }
}
