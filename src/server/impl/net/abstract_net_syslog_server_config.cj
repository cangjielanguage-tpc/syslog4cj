package syslog4cj.server.impl.net

import syslog4cj.constants.SYSLOG_PORT_DEFAULT
import syslog4cj.server.impl.AbstractSyslogServerConfig

/**
 * 抽象网络 Syslog 服务器配置基类
 */
public abstract class AbstractNetSyslogServerConfig <: AbstractSyslogServerConfig {
    /**
     * 监听主机地址（默认：空字符串）
     */
    protected var host: String = String.empty

    /**
     * 监听端口号（默认：514）
     */
    protected var port = SYSLOG_PORT_DEFAULT

    /**
     * 获取监听主机地址
     * 
     * @return 主机地址
     */
    public func getHost(): String {
        return this.host
    }

    /**
     * 设置监听主机地址
     * 
     * @param host 新的主机地址
     */
    public func setHost(host: String) {
        this.host = host
    }

    /**
     * 获取监听端口号
     * 
     * @return 端口号
     */
    public func getPort(): UInt16 {
        return this.port
    }

    /**
     * 设置监听端口号
     * 
     * @param port 新的端口号
     */
    public func setPort(port: UInt16) {
        this.port = port
    }
}
