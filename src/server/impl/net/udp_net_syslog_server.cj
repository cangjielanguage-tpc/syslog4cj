package syslog4cj.server.impl.net

import syslog4cj.common.SyslogUtility
import syslog4cj.constants.SYSLOG_BUFFER_SIZE
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.impl.AbstractSyslogServer
import std.net.UdpSocket
import std.net.SocketAddress
import std.net.IPSocketAddress
import std.net.SocketException
import std.net.IPAddress
import std.io.IOException

/**
 * UDP Syslog 服务器实现类
 */
public class UDPNetSyslogServer <: AbstractSyslogServer {
    /**
     * UDP 套接字
     */
    protected var ds: ?UdpSocket = None

    /**
     * 初始化服务器（空实现）
     */
    public func initialize(): Unit {
    }

    /**
     * 关闭服务器
     */
    public func shutdown() {
        super.shutdown()

        if (this.syslogServerConfig.getOrThrow().getShutdownWait() > 0) {
            sleep(this.syslogServerConfig.getOrThrow().getShutdownWait() * Duration.millisecond)
        }

        if (this.ds.isSome() && !this.ds.getOrThrow().isClosed()) {
            this.ds.getOrThrow().close()
        }
    }

    /**
     * 创建 UDP 套接字
     * 
     * @return 绑定的 UDP 套接字
     */
    protected func createUdpSocket(): UdpSocket {
        var udpSocket: ?UdpSocket = None

        if (this.syslogServerConfig.getOrThrow().getHost() != String.empty) {
            var addressHost = IPAddress.tryParse(this.syslogServerConfig.getOrThrow().getHost())
            if (addressHost.isNone()) {
                addressHost = IPAddress.resolve(this.syslogServerConfig.getOrThrow().getHost())[0]
            }
            var addressPort: UInt16 = this.syslogServerConfig.getOrThrow().getPort()
            var address: SocketAddress = IPSocketAddress(addressHost.getOrThrow(), addressPort)

            udpSocket = UdpSocket(bindAt: address)
        } else {
            udpSocket = UdpSocket(bindAt: this.syslogServerConfig.getOrThrow().getPort())
        }

        return udpSocket.getOrThrow()
    }

    /**
     * 服务器主循环
     */
    public func run() {
        try {
            this.ds = createUdpSocket()
            this.ds.getOrThrow().bind()
            this._shutdown = false
        } catch (se: SocketException) {
            return;
        }

        var receiveData: Array<Byte> = Array<Byte>(syslogBufferSize(), repeat: 0)
        handleInitialize(this)
        while (!this._shutdown) {
            var remote: ?SocketAddress = None
            var receivelength: Int64 = 0
            try {
                (remote, receivelength) = this.ds.getOrThrow().receiveFrom(receiveData)
                if (receivelength > 0) {
                    var event: SyslogServerEventIF = createEvent(this.getConfig().getOrThrow(), receiveData,
                        receivelength, remote.getOrThrow())
                    handleEvent(None, this, remote.getOrThrow(), event)
                }
            } catch (se: SocketException) {
                if (se.message.indexOf("Socket is already closed").isNone()) {
                    handleException(None, this, remote, se)
                }
            } catch (ioe: IOException) {
                handleException(None, this, remote, ioe)
            }
        }

        handleDestroy(this)
    }

    /**
     * 获取缓冲区大小
     * 
     * @return 接收缓冲区大小（字节）
     */
    private func syslogBufferSize() {
        if (getConfig() is UDPNetSyslogServerConfig) {
            return (getConfig() as UDPNetSyslogServerConfig).getOrThrow().getMaxMessageSize()
        }
        return SYSLOG_BUFFER_SIZE
    }
}
