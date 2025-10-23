package syslog4cj.impl.unix

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.common.SyslogRuntimeException
import std.net.SocketDomain
import std.net.SocketType
import std.net.ProtocolType
import syslog4cj.constants.SYSLOG_SOCKET_DOMAIN_DEFAULT
import syslog4cj.constants.SYSLOG_SOCKET_TYPE_DEFAULT
import syslog4cj.constants.SYSLOG_SOCKET_PROTOCOL_DEFAULT
import syslog4cj.constants.SYSLOG_SOCKET_PATH_DEFAULT

/**
 * Unix 域套接字 Syslog 配置类
 */
@When[os != "Windows"]
public class UnixSocketSyslogConfig <: AbstractSyslogConfig {
    /**
     * 套接字类型
     */
    protected var `type` = SYSLOG_SOCKET_TYPE_DEFAULT
    
    /**
     * 套接字域
     */
    protected var domain = SYSLOG_SOCKET_DOMAIN_DEFAULT
    
    /**
     * 套接字协议
     */
    protected var protocol = SYSLOG_SOCKET_PROTOCOL_DEFAULT
    
    /**
     * 套接字文件路径（默认：/dev/log）
     */
    protected var path = SYSLOG_SOCKET_PATH_DEFAULT

    /**
     * 创建默认配置
     * 
     */
    public init() {
        // Unix-based socket does not need localName sent
        this.setSendLocalName(false)
        this.setIdent("syslog4cj")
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
     * 使用设施类型和套接字路径创建配置
     * 
     * @param facility Syslog 设施类型
     * @param path Unix 套接字文件路径
     */
    public init(facility: Int64, path: String) {
        this.facility = facility
        this.path = path
    }

    /**
     * 使用套接字路径创建配置
     * 
     * @param path Unix 套接字文件路径
     */
    public init(path: String) {
        this.path = path
    }

    /**
     * 创建对应的 UnixSocketSyslog 实例
     * 
     * @return Unix 套接字 Syslog 实例
     */
    public override func createNewInstance() {
        return UnixSocketSyslog()
    }

    /**
     * 获取主机地址（不适用）
     * 
     * @return 空字符串（Unix 套接字不使用主机地址）
     */
    public override func getHost() {
        return ""
    }

    /**
     * 获取端口号（不适用）
     * 
     * @return 0（Unix 套接字不使用端口号）
     */
    public override func getPort() {
        return 0u16
    }

    /**
     * 设置主机地址（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setHost(_: String) {
        throw SyslogRuntimeException("Host not appropriate for class \"UnixSocketSyslogConfig\"")
    }

    /**
     * 设置端口号（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setPort(_: UInt16) {
        throw SyslogRuntimeException("Port not appropriate for class \"UnixSocketSyslogConfig\"")
    }

    /**
     * 获取套接字域
     * 
     * @return 套接字域（如 AF_UNIX）
     */
    public func getDomain() {
        return this.domain
    }

    /**
     * 获取套接字协议
     * 
     * @return 套接字协议号
     */
    public func getProtocol() {
        return this.protocol
    }

    /**
     * 获取套接字文件路径
     * 
     * @return Unix 套接字文件路径
     */
    public func getPath() {
        return this.path
    }

    /**
     * 设置套接字文件路径
     * 
     * @param path 新的 Unix 套接字文件路径
     */
    public func setPath(path: String) {
        this.path = path
    }

    /**
     * 获取套接字类型
     * 
     * @return 套接字类型（如 SOCK_STREAM）
     */
    public func getType() {
        return this.`type`
    }

    /**
     * 设置套接字类型
     * 
     * @param type 新的套接字类型
     */
    public func setType(`type`: SocketType) {
        this.`type` = `type`
    }

    /**
     * 获取最大队列大小（不适用）
     * 
     * @return -1（Unix 套接字不使用队列机制）
     */
    public override func getMaxQueueSize() {
        return -1
    }

    /**
     * 设置最大队列大小（不支持）
     * 
     * @throws SyslogRuntimeException 总是抛出异常
     */
    public override func setMaxQueueSize(_: Int64) {
        throw SyslogRuntimeException("UnixSyslog protocol does not uses a queueing mechanism")
    }
}
