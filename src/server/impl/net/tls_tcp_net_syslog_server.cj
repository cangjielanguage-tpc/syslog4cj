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


/**
 * TLS TCP Syslog 服务器实现
 */
public class TlsTCPNetSyslogServer <: TCPNetSyslogServer {
    /**
     * TLS 专用配置
     */
    protected var tlsSyslogServerConfig: ?TlsTCPNetSyslogServerConfigIF = None
    
    /**
     * TLS 会话上下文（支持会话恢复）
     */
    private var tlsSessionContext: TlsSessionContext = TlsSessionContext.fromName("syslog4cj-tls")

    /**
     * 初始化 TLS 服务器
     * 
     * @throws SyslogRuntimeException 配置类型不匹配时抛出
     */
    public func initialize(): Unit {
        super.initialize()

        try {
            this.tlsSyslogServerConfig = (this.tcpNetSyslogServerConfig.getOrThrow() as TlsTCPNetSyslogServerConfigIF).
                getOrThrow()
        } catch (ne: NoneValueException) {
            throw SyslogRuntimeException("config must be of type TlsTCPNetSyslogServerConfigIF")
        }
    }

    /**
     * 创建 TLS 套接字处理器
     * 
     * @param session 会话对象
     * @param server 服务器实例
     * @param socket 基础 TCP 套接字
     * @return TLS 套接字处理器
     */
    protected override func createSocketHandler(session: Session, server: SyslogServerIF, socket: TcpSocket) {
        return TlsNetSyslogSocketHandler(session, this, socket,
            this.tlsSyslogServerConfig.getOrThrow().getTlsServerConfig(), tlsSessionContext)
    }
}

/**
 * TLS Syslog 套接字处理器
 */
public class TlsNetSyslogSocketHandler <: TCPNetSyslogSocketHandler {
    /**
     * TLS 加密套接字
     */
    private var tlsSocket: ?TlsSocket = None
    
    /**
     * 初始化异常（握手失败时存储）
     */
    private var initException: ?Exception = None

     /**
     * 创建 TLS 套接字处理器
     * 
     * @param session 会话对象
     * @param server 服务器实例
     * @param socket 基础 TCP 套接字
     * @param tlsServerConfig TLS 服务器配置
     * @param tlsSessionContext TLS 会话上下文
     */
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

    /**
     * 获取输入流（TLS 解密后的数据）
     * 
     * @return TLS 解密输入流
     * @throws Exception 如果初始化失败则抛出异常
     */
    protected override func getInputStream(): InputStream {
        if (this.initException.isSome()) {
            throw initException.getOrThrow()
        }
        return this.tlsSocket.getOrThrow()
    }
}
