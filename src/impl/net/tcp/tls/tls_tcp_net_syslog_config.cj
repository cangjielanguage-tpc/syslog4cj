package syslog4cj.impl.net.tcp.tls

import syslog4cj.impl.net.tcp.TCPNetSyslogConfig
import syslog4cj.impl.AbstractSyslogWriter
import net.tls.TlsClientConfig

public class TlsTCPNetSyslogConfig <: TCPNetSyslogConfig {
    protected var clientConfig = TlsClientConfig()

    public init(facility: Int64, host: String, port: UInt16) {
        super(facility, host, port)
    }

    public init(facility: Int64, host: String) {
        super(facility, host)
    }

    public init(facility: Int64) {
        super(facility)
    }

    public init(host: String, port: UInt16) {
        super(host, port)
    }

    public init(host: String) {
        super(host)
    }

    public func getTlsConfig() {
        return this.clientConfig
    }

    public func setTlsConfig(config: TlsClientConfig) {
        this.clientConfig = config
    }

    public override func createSyslogWriter() {
        return TlsTCPNetSyslogWriter() as AbstractSyslogWriter
    }
}
