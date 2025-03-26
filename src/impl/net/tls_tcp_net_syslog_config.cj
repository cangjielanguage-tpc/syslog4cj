package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslogWriter
import net.tls.TlsClientConfig

/**
 * TlsTCPNetSyslogConfig配置类
 */
public class TlsTCPNetSyslogConfig <: TCPNetSyslogConfig {
    protected var clientConfig = TlsClientConfig()

    /**
     * 构造函数
     */
    public init() {
        super()
    }

    /**
     * 构造函数
     * @param facility 设施码
     * @param host 主机地址
     * @param port 端口号
     */
    public init(facility: Int64, host: String, port: UInt16) {
        super(facility, host, port)
    }

    /**
     * 构造函数
     * @param facility 设施码
     * @param host 主机地址
     */
    public init(facility: Int64, host: String) {
        super(facility, host)
    }

    /**
     * 构造函数
     * @param facility 设施码
     */
    public init(facility: Int64) {
        super(facility)
    }

    /**
     * 构造函数
     * @param host 主机地址
     * @param port 端口号
     */
    public init(host: String, port: UInt16) {
        super(host, port)
    }

    /**
     * 构造函数
     * @param host 主机地址
     */
    public init(host: String) {
        super(host)
    }

    /**
     * 获取 TLS 配置
     * @return TLS 配置
     */
    public func getTlsConfig() {
        return this.clientConfig
    }

    /**
     * 设置 TLS 配置
     * @param config TLS 配置
     */
    public func setTlsConfig(config: TlsClientConfig) {
        this.clientConfig = config
    }

    /**
     * 创建 Syslog Writer
     * @return Syslog Writer 实例
     */
    public override func createSyslogWriter() {
        return TlsTCPNetSyslogWriter() as AbstractSyslogWriter
    }
}
