package syslog4cj.server.impl.net

import syslog4cj.server.common.SyslogServerIF
import net.tls.TlsServerConfig
import std.fs.File
import crypto.x509.{X509Certificate, PrivateKey}

/**
 * TLS TCP Syslog 服务器配置实现类
 */
public class TlsTCPNetSyslogServerConfig <: TCPNetSyslogServerConfig & TlsTCPNetSyslogServerConfigIF {
    /**
     * TLS 服务器配置
     */
    private var tlsServerConfig: TlsServerConfig

    /**
     * 使用 TLS 配置对象创建配置
     * 
     * @param tlsServerConfig TLS 服务器配置
     */
    public init(tlsServerConfig: TlsServerConfig) {
        this.tlsServerConfig = tlsServerConfig
    }

    /**
     * 使用证书文件创建配置
     * 
     * @param certificatePath 证书文件路径
     * @param certificateKeyPath 私钥文件路径
     */
    public init(certificatePath: String, certificateKeyPath: String) {
        let pem = String.fromUtf8(File.readFrom(certificatePath))
        let keyText = String.fromUtf8(File.readFrom(certificateKeyPath))

        let certificate = X509Certificate.decodeFromPem(pem)
        let privateKey = PrivateKey.decodeFromPem(keyText)

        this.tlsServerConfig = TlsServerConfig(certificate, privateKey)
    }

    /**
     * 获取 TLS 服务器配置
     * 
     * @return 当前 TLS 配置对象
     */
    public override func getTlsServerConfig(): TlsServerConfig {
        return tlsServerConfig
    }

    /**
     * 设置 TLS 服务器配置
     * 
     * @param tlsServerConfig 新的 TLS 配置对象
     */
    public override func setTlsServerConfig(tlsServerConfig: TlsServerConfig): Unit {
        this.tlsServerConfig = tlsServerConfig
    }

    /**
     * 创建对应的 TLS Syslog 服务器实例
     * 
     * @return TLS TCP Syslog 服务器实例
     */
    public override func createSyslogServer(): SyslogServerIF {
        return TlsTCPNetSyslogServer()
    }
}
