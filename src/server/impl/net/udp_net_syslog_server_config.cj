package syslog4cj.server.impl.net

import syslog4cj.constants.SYSLOG_BUFFER_SIZE
import syslog4cj.server.common.SyslogServerIF
import std.reflect.ClassTypeInfo
import std.reflect.TypeInfo

/**
 * UDP Syslog 服务器配置类
 */
public class UDPNetSyslogServerConfig <: AbstractNetSyslogServerConfig {
    /**
     * 最大消息大小（字节）
     */
    private var maxMessageSize = SYSLOG_BUFFER_SIZE

    /**
     * 创建默认配置
     */
    public init() {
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
     * @param maxMessageSize 最大消息大小
     */
    public init(host: String, port: UInt16, maxMessageSize: Int64) {
        this.host = host
        this.port = port
        this.maxMessageSize = maxMessageSize
    }

    /**
     * 获取最大消息大小
     * 
     * @return 最大允许的消息字节数
     */
    public func getMaxMessageSize() {
        return maxMessageSize
    }

    /**
     * 设置最大消息大小
     * 
     * @param maxMessageSize 新的最大消息大小
     */
    public func setMaxMessageSize(maxMessageSize: Int64) {
        this.maxMessageSize = maxMessageSize
    }

    /**
     * 创建对应的 UDP Syslog 服务器实例
     * 
     * @return UDP Syslog 服务器实例
     */
    public func createSyslogServer(): SyslogServerIF {
        return UDPNetSyslogServer()
    }
}
