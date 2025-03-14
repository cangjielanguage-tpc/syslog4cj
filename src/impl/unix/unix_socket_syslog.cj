package syslog4cj.impl.unix

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.net.RawSocket
import std.net.RawAddress
import std.net.SocketDomain
import std.net.UnixSocketAddress
import std.net.SocketType
import std.net.ProtocolType
import std.sync.ReentrantMutex

@When[os != "Windows"]
public class UnixSocketSyslog <: AbstractSyslog {
    protected let LOCK = ReentrantMutex()
    protected var unixSocketSyslogConfig: ?UnixSocketSyslogConfig = None
    protected var socket: ?RawSocket = None

    public func initialize() {
        this.unixSocketSyslogConfig = (this.syslogConfig.getOrThrow() as UnixSocketSyslogConfig).getOrThrow {
            throw SyslogRuntimeException("config must be of type UnixSocketSyslogConfig")
        }
    }

    protected func connect() {
        let config = unixSocketSyslogConfig.getOrThrow()
        synchronized(LOCK) {
            let rs = RawSocket(config.getDomain(), config.getType(), config.getProtocol())
            rs.connect(RawAddress(UnixSocketAddress(config.getPath()).getAddressBytes()))
            this.socket = rs
        }
    }

    protected override func write(level: Int64, message: Array<Byte>) {
        if (this.socket.isNone()) {
            connect()
        }
        if (let Some(rs) <- this.socket) {
            rs.send(message, 0)
        }
    }

    public override func flush(): Unit {
        shutdown()
    }

    public override func shutdown(): Unit {
        this.socket?.close()
        this.socket = None
    }

    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    public override func returnWriter(_: AbstractSyslogWriter) {
        //
    }
}
