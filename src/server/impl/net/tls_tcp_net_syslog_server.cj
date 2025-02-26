package syslog4cj.server.impl.net

import syslog4cj.server.common.SyslogServerIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.server.common.Session
import std.io.InputStream
import std.fs.File
import crypto.x509.{X509Certificate, PrivateKey}
import std.net.TcpSocket
import std.net.SocketException
import net.tls.TlsSocket
import net.tls.TlsServerConfig
import net.tls.TlsSessionContext

public class TlsTCPNetSyslogServer <: TCPNetSyslogServer {
    protected var tlsSyslogServerConfig: ?TlsTCPNetSyslogServerConfigIF = None
    private var tlsSessionContext: TlsSessionContext = TlsSessionContext.fromName("syslog4cj-tls")

    public func initialize(): Unit {
        super.initialize()

        try {
            this.tlsSyslogServerConfig = (this.tcpNetSyslogServerConfig.getOrThrow() as TlsTCPNetSyslogServerConfigIF).
                getOrThrow()
        } catch (ne: NoneValueException) {
            throw SyslogRuntimeException("config must be of type TlsTCPNetSyslogServerConfigIF")
        }
    }

    protected override func createSocketHandler(session: Session, server: SyslogServerIF, socket: TcpSocket) {
        return TlsNetSyslogSocketHandler(session, this, socket,
            this.tlsSyslogServerConfig.getOrThrow().getTlsServerConfig(), tlsSessionContext)
    }
}

public class TlsNetSyslogSocketHandler <: TCPNetSyslogSocketHandler {
    private var tlsSocket: ?TlsSocket = None
    private var initException: ?Exception = None

    public TlsNetSyslogSocketHandler(sessions: Session, server: SyslogServerIF, socket: TcpSocket,
        tlsServerConfig: TlsServerConfig, tlsSessionContext: ?TlsSessionContext) {
        super(sessions, server, socket)
        try {
            let tlsSocket = TlsSocket.server(socket, serverConfig: tlsServerConfig, sessionContext: tlsSessionContext)
            tlsSocket.handshake()
            this.tlsSocket = tlsSocket
        } catch (e: Exception) {
            this.initException = SocketException("Error in TLS socket: ${e}")
        }
    }

    protected override func getInputStream(): InputStream {
        if (this.initException.isSome()) {
            throw initException.getOrThrow()
        }
        return this.tlsSocket.getOrThrow()
    }
}
