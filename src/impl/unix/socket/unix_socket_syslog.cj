package syslog4cj.impl.unix.socket

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.net.RawSocket
import std.net.RawAddress
import std.net.UnixSocketAddress
import std.sync.ReentrantMutex

@When[os != "Windows"]
foreign {
    func socket(domain: Int32, `type`: Int32, protocol: Int32): Int32

    func connect(fd: Int32, addr: CPointer<Byte>, addrlen: Int32): Int32

    func close(fd: Int32): Int32

    func write(fd: Int32, buffer: CPointer<Byte>, count: Int32): Int32
}

@When[os != "Windows"]
public class UnixSocketSyslog <: AbstractSyslog {
    protected let LOCK = ReentrantMutex()

    protected var unixSocketSyslogConfig: ?UnixSocketSyslogConfig = None
    protected var fd: Int32 = -1

    public func initialize() {
        this.unixSocketSyslogConfig = (this.syslogConfig.getOrThrow() as UnixSocketSyslogConfig).getOrThrow {
            throw SyslogRuntimeException("config must be of type UnixSocketSyslogConfig")
        }
    }

    protected func connect() {
        synchronized(LOCK) {
            if (this.fd != -1) {
                return
            }
            let config = this.unixSocketSyslogConfig.getOrThrow()
            unsafe {
                this.fd = socket(config.getDomain(), config.getType(), config.getProtocol())
                if (this.fd == -1) {
                    return
                }
                let addr = UnixSocketAddress(config.getPath()).getAddressBytes()
                let cAddr = LibC.malloc<Byte>(count: addr.size)
                for (i in 0..addr.size) {
                    (cAddr + i).write(addr[i])
                }
                let c = connect(this.fd, cAddr, Int32(addr.size))
                LibC.free(cAddr)
                if (c == -1) {
                    close(this.fd)
                    this.fd = -1
                }
            }
        }
    }

    protected override func write(level: Int64, message: Array<Byte>) {
        if (this.fd == -1) {
            connect()
        }
        if (this.fd == -1) {
            return
        }
        unsafe {
            let buffer = LibC.malloc<Byte>(count: message.size)
            for (i in 0..message.size) {
                (buffer + i).write(message[i])
            }
            write(this.fd, buffer, Int32(message.size))
            LibC.free(buffer)
        }
    }

    public override func flush() {
        shutdown()
    }

    public override func shutdown() {
        if (this.fd == -1) {
            return
        }
        unsafe {
            close(this.fd)
        }

        this.fd = -1
    }

    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    public override func returnWriter(_: AbstractSyslogWriter) {
        //
    }
}
