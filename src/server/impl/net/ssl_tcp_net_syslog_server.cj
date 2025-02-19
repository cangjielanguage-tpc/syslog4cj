package syslog4cj.server.impl.net

import net.tls.TlsServerConfig
import std.fs.File
import crypto.x509.{X509Certificate, PrivateKey}


// TODO
public class SSLTCPNetSyslogServer <: TCPNetSyslogServer {
    let certificatePath: String
    let certificateKeyPath: String
    var tlsServerConfig: ?TlsServerConfig = None

    init(certificatePath: String, certificateKeyPath: String) {
        this.certificatePath = certificatePath
        this.certificateKeyPath = certificateKeyPath
    }

    public func initialize(): Unit {
        super.initialize()
        let pem = File.readFrom(certificatePath).toString()
        let keyText = File.readFrom(certificateKeyPath).toString()

        let certificate = X509Certificate.decodeFromPem(pem)
        let privateKey = PrivateKey.decodeFromPem(keyText)

        this.tlsServerConfig = TlsServerConfig(certificate, privateKey)
    }
}
