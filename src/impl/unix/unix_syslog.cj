package syslog4cj.impl.unix

import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.common.SyslogRuntimeException
import std.sync.ReentrantMutex

@When[os != "Windows"]
foreign {
    func openlog(ident: CPointer<Byte>, option: Int32, facility: Int32): Unit

    func syslog(priority: Int32, format: CString, message: CString): Unit

    func closelog(): Unit
}

@When[os != "Windows"]
public class UnixSyslog <: AbstractSyslog {
    protected static let LOCK = ReentrantMutex()
    protected static var openlogCalled = false
    protected static var currentFacility = -1

    protected var unixSyslogConfig: ?UnixSyslogConfig = None

    public func initialize() {
        this.unixSyslogConfig = (this.syslogConfig.getOrThrow() as UnixSyslogConfig).getOrThrow {
            SyslogRuntimeException("config must be of type UnixSyslogConfig")
        }
    }

    protected override func write(level: Int64, message: Array<Byte>) {
        // NO-OP
    }

    protected static func _write(level: Int64, message: String, config: UnixSyslogConfig) {
        synchronized(LOCK) {
            if (currentFacility != config.getFacility()) {
                if (openlogCalled) {
                    unsafe { closelog() }
                    openlogCalled = false
                }

                currentFacility = config.getFacility()
            }

            if (!openlogCalled) {
                let ident = config.getIdent()
                var identBuffer = CPointer<Byte>()
                if (!ident.isAsciiBlank()) {
                    identBuffer = LibC.malloc<Byte>(count: ident.size + 1)
                    unsafe {
                        var p = identBuffer
                        for (b in ident) {
                            p.write(b)
                            p = p + 1
                        }
                        p.write(0)
                    }
                }
                unsafe {
                    openlog(identBuffer, Int32(config.getOption()), Int32(currentFacility))
                    if (identBuffer.isNotNull()) {
                        LibC.free(identBuffer)
                    }
                }
                openlogCalled = true
            }

            unsafe {
                let priority = currentFacility | level
                let fmt = LibC.mallocCString("%s")
                let cMessage = LibC.mallocCString(message)
                syslog(Int32(priority), fmt, cMessage)
                LibC.free(fmt)
                LibC.free(cMessage)
            }
        }
    }

    public override func log(messageProcessor: SyslogMessageProcessorIF, level: Int64, message: String) {
        _write(level, message, this.unixSyslogConfig.getOrThrow())
    }

    public override func flush() {
        synchronized(LOCK) {
            unsafe {
                closelog()
            }
            openlogCalled = false
        }
    }

    public override func shutdown() {
        flush()
    }

    public override func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    public override func returnWriter(syslogWriter: AbstractSyslogWriter) {
        //
    }
}
