package syslog4cj.server.impl.event

import syslog4cj.server.common.SyslogServerSessionEventHandlerIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.common.Session
import syslog4cj.common.SyslogUtility
import std.io.OutputStream
import std.net.SocketAddress
import std.time.DateTime
import std.console.Console

public open class OutputStreamSyslogServerEventHandler <: SyslogServerSessionEventHandlerIF {
    protected let output: OutputStream

    public init(output: OutputStream) {
        this.output = output
    }

    public open override func sessionOpened(session: Session, syslogServer: SyslogServerIF,
        socketAddress: ?SocketAddress): Unit {
    }

    public open override func event(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        event: SyslogServerEventIF): Unit {
        let date = (event.getDate() ?? DateTime.now()).toString()
        let facility = SyslogUtility.getFacilityString(event.getFacility())
        let level = SyslogUtility.getLevelString(event.getLevel())
        this.output.write("{${facility}} ${date} ${level} ${event.getMessage()}\n".toArray())
    }

    public open override func exception(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        exception: Exception): Unit {
    }

    public open override func sessionClosed(session: Session, syslogServer: SyslogServerIF,
        socketAddress: ?SocketAddress, timeout: Bool): Unit {
    }

    public open override func initialize(syslogServer: SyslogServerIF): Unit {
    }

    public open override func destroy(syslogServer: SyslogServerIF): Unit {
    }
}

public open class StdOutSyslogServerEventHandler <: OutputStreamSyslogServerEventHandler {
    public init() {
        super(Console.stdOut)
    }
}
