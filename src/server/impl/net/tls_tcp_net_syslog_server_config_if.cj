package syslog4cj.server.impl.net

import net.tls.TlsServerConfig

/**
 * TLS TCP Syslog 服务器配置接口
 */
public interface TlsTCPNetSyslogServerConfigIF <: TCPNetSyslogServerConfigIF {
    /**
     * 设置 TLS 服务器配置
     * 
     * @param tlsServerConfig TLS 服务器配置对象
     */
    func setTlsServerConfig(tlsServerConfig: TlsServerConfig): Unit

    /**
     * 获取 TLS 服务器配置
     * 
     * @return 当前 TLS 配置对象
     */
    func getTlsServerConfig(): TlsServerConfig
}
