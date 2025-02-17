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

public class UDPNetSyslogServer <: AbstractSyslogServer {
    protected var ds: ?UdpSocket = None

    public func _initialize(): Unit {
    }

    public func shutdown() {
        super.shutdown()

        if (this.syslogServerConfig.getOrThrow().getShutdownWait() > 0) {
            sleep(this.syslogServerConfig.getOrThrow().getShutdownWait() * Duration.millisecond)
        }

        if (this.ds.isSome() && !this.ds.getOrThrow().isClosed()) {
            this.ds.getOrThrow().close()
        }
    }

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

    public func run() {
        try {
            this.ds = createUdpSocket()
            this._shutdown = false
        } catch (se: SocketException) {
            return;
        }

        var receiveData: Array<Byte> = Array<Byte>(syslogBufferSize(), repeat: 0)

        handleInitialize(this)

        while (!this._shutdown) {
            try {
                var receivelength: Int64 = this.ds.getOrThrow().receive(receiveData)
                if (receivelength > 0) {
                    var event: SyslogServerEventIF = createEvent(this.getConfig().getOrThrow(), receiveData,
                        receivelength, ds.getOrThrow().remoteAddress.getOrThrow())
                    handleEvent(None, this, ds.getOrThrow(), event)
                }
            } catch (se: SocketException) {
                var i: ?Int64 = None
                if (!se.message.isEmpty()) {
                    i = se.message.toAsciiLower().indexOf("socket closed")
                }

                if (i.isNone()) {
                    handleException(None, this, ds.getOrThrow().remoteAddress.getOrThrow(), se)
                }
            } catch (ioe: IOException) {
                handleException(None, this, ds.getOrThrow().remoteAddress.getOrThrow(), ioe)
            }
        }

        handleDestroy(this);
    }

    private func syslogBufferSize() {
        if (getConfig() is UDPNetSyslogServerConfig) {
            return (getConfig() as UDPNetSyslogServerConfig).getOrThrow().getMaxMessageSize()
        }
        return SYSLOG_BUFFER_SIZE
    }
}
