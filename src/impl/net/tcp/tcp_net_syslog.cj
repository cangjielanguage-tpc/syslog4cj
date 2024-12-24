package syslog4cj.impl.net.tcp

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogConfigIF
import syslog4cj.impl.net.AbstractNetSyslog
import syslog4cj.impl.AbstractSyslogWriter
import std.sync.ReentrantMutex

public class TCPNetSyslog <: AbstractNetSyslog {
    private let lock = ReentrantMutex()

    protected var writer: ?TCPNetSyslogWriter = None

    protected var tcpNetSyslogConfig: ?TCPNetSyslogConfigIF = None

    public override func initialize() {
        super.initialize()

        try {
            this.tcpNetSyslogConfig = (this.syslogConfig.getOrThrow() as TCPNetSyslogConfigIF)
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must implement interface TCPNetSyslogConfigIF")
        }
    }

    public func getWriter(): ?AbstractSyslogWriter {
        return getWriter(true)
    }

    public func getWriter(create: Bool): ?AbstractSyslogWriter {
        synchronized(lock) {
            if (this.writer.isSome() || !create) {
                return this.writer ?? None
            }

            this.writer = (createWriter().getOrThrow() as TCPNetSyslogWriter)

            if (this.tcpNetSyslogConfig.getOrThrow().isThreaded()) {
                createWriterThread(this.writer.getOrThrow())
            }

            return this.writer ?? None
        }
    }

    protected override func write(level: Int64, message: Array<Byte>): Unit {
        let syslogWriter = getWriter().getOrThrow()

        try {
            if (syslogWriter.hasThread()) {
                syslogWriter.queue(level, message)
            } else {
                synchronized(syslogWriter.lock) {
                    syslogWriter.write(message)
                }
            }
        } finally {
            returnWriter(syslogWriter)
        }
    }

    public override func flush(): Unit {
        let syslogWriter = getWriter(false)
        syslogWriter?.flush()
    }

    public func shutdown(): Unit {
        let syslogWriter = getWriter(false)
        syslogWriter?.shutdown()
    }

    public func returnWriter(syslogWriter: AbstractSyslogWriter) {
        //
    }
}
