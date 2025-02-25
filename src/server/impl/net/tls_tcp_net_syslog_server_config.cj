package syslog4cj.server.impl.net

import syslog4cj.server.common.SyslogServerIF
import net.tls.TlsServerConfig
import std.fs.File
import crypto.x509.{X509Certificate, PrivateKey}

public class TlsTCPNetSyslogServerConfig <: TCPNetSyslogServerConfig & TlsTCPNetSyslogServerConfigIF {
    private var tlsServerConfig: TlsServerConfig

    public init(tlsServerConfig: TlsServerConfig) {
        this.tlsServerConfig = tlsServerConfig
    }

    public init(certificatePath: String, certificateKeyPath: String) {
        let pem = String.fromUtf8(File.readFrom(certificatePath))
        let keyText = String.fromUtf8(File.readFrom(certificateKeyPath))

        let certificate = X509Certificate.decodeFromPem(pem)
        let privateKey = PrivateKey.decodeFromPem(keyText)

        this.tlsServerConfig = TlsServerConfig(certificate, privateKey)
    }

    public override func getTlsServerConfig(): TlsServerConfig {
        return tlsServerConfig
    }

    public override func setTlsServerConfig(tlsServerConfig: TlsServerConfig): Unit {
        this.tlsServerConfig = tlsServerConfig
    }

    public override func createSyslogServer(): SyslogServerIF {
        return TlsTCPNetSyslogServer()
    }
}
