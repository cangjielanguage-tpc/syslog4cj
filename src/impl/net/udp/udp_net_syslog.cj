package syslog4cj.impl.net.udp

import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.net.AbstractNetSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.net.UdpSocket
import std.net.SocketException
import std.net.IPSocketAddress
import std.sync.ReentrantMutex

public class UDPNetSyslog <: AbstractNetSyslog {
    private let lock = ReentrantMutex()

    protected var socket: ?UdpSocket = None

    public override func initialize(): Unit {
        super.initialize()
        createDatagramSocket(true)
    }

    protected func createDatagramSocket(initialize: Bool) {
        synchronized(lock) {
            try {
                let s = UdpSocket(bindAt: 0)
                s.bind()
                this.socket = s
            } catch (se: SocketException) {
                if (initialize) {
                    if (this.syslogConfig.getOrThrow().isThrowExceptionOnInitialize()) {
                        throw SyslogRuntimeException(se.toString())
                    }
                } else {
                    throw SyslogRuntimeException(se.toString())
                }
            }

            if (this.socket.isNone()) {
                throw SyslogRuntimeException("Cannot seem to get a Datagram socket")
            }
        }
    }

    public override func flush() {
        shutdown()
        createDatagramSocket(true)
    }

    public override func shutdown() {
        this.socket?.close()
        this.socket = None
    }

    public override func write(level: Int64, message: Array<Byte>) {
        if (this.socket.isNone()) {
            createDatagramSocket(false)
        }
        let hostAddress = getHostAddress()
        var attempts = 0
        let _config = this.netSyslogConfig.getOrThrow()
        while (attempts != -1 && attempts < (_config.getWriteRetries() + 1)) {
            try {
                this.socket.getOrThrow().sendTo(IPSocketAddress(hostAddress, _config.getPort()), message)
                attempts = -1
            } catch (se: SocketException) {
                if (attempts == (_config.getWriteRetries() + 1)) {
                    throw SyslogRuntimeException(se.toString())
                }
            }
        }
    }

    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    public func returnWriter(syslogWriter: AbstractSyslogWriter) {
        //
    }
}
