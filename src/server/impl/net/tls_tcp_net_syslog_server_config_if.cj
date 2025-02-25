package syslog4cj.server.impl.net

import net.tls.TlsServerConfig

public interface TlsTCPNetSyslogServerConfigIF <: TCPNetSyslogServerConfigIF {
    func setTlsServerConfig(tlsServerConfig: TlsServerConfig): Unit
    func getTlsServerConfig(): TlsServerConfig
}
