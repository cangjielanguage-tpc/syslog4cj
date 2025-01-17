package syslog4cj.impl.net.tcp.tls

import syslog4cj.impl.net.tcp.TCPNetSyslogWriter
import syslog4cj.common.SyslogRuntimeException
import std.net.TcpSocket
import std.net.StreamingSocket
import std.io.OutputStream
import std.net.IPAddress
import std.net.IPSocketAddress
import net.tls.TlsSocket
import net.tls.TlsSession

/**
 * TlsTCPNetSyslogWriter实现类
 */
public class TlsTCPNetSyslogWriter <: TCPNetSyslogWriter {
    protected var tlsSocket: ?TlsSocket = None
    protected var tlsSession: ?TlsSession = None

    /**
     * 获取输出流
     * @return 输出流
     */
    public override func getOutput() {
        return tlsSocket.getOrThrow()
    }

    /**
     * 创建 Socket 连接
     * @param hostAddress 主机地址
     * @param port 端口号
     * @param keepalive 是否保持连接
     */
    public override func createSocket(hostAddress: IPAddress, port: UInt16, keepalive: Bool) {
        let config = (this.tcpNetSyslog.getOrThrow().getConfig() as TlsTCPNetSyslogConfig).getOrThrow {
            SyslogRuntimeException("config must be TlsTCPNetSyslogConfig")
        }

        let s = super.createSocket(hostAddress, port, keepalive)
        try {
            let tls = TlsSocket.client(s, session: tlsSession, clientConfig: config.clientConfig)
            tls.handshake()
            this.tlsSocket = tls
            this.tlsSession = tls.session
        } catch (e: Exception) {
            super.closeSocket(s)
            this.tlsSocket = None
            this.tlsSession = None
            throw SyslogRuntimeException("tls handshake failed.")
        }

        return s
    }
}
