package syslog4cj.server.impl

import syslog4cj.constants.*
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import std.reflect.ClassTypeInfo
import std.reflect.TypeInfo
import std.collection.ArrayList
import std.time.DateTimeFormat

/**AbstractSyslogServerConfig 提供了 SyslogServerConfigIF 配置接口的基础抽象实现。*/
public abstract class AbstractSyslogServerConfig <: SyslogServerConfigIF {

    // public func getSyslogServerClass(): ClassTypeInfo
    public func createSyslogServer(): SyslogServerIF

    protected var shutdownWait = SERVER_SHUTDOWN_WAIT_DEFAULT

    protected var eventHandlers: ArrayList<SyslogServerEventHandlerIF> = ArrayList<SyslogServerEventHandlerIF>()

    protected var useStructuredData: Bool = USE_STRUCTURED_DATA_DEFAULT

    protected var dateTimeFormatter: ?DateTimeFormat = None

    protected var useDaemonThread: Bool = USE_DAEMON_THREAD_DEFAULT
    protected var threadPriority = THREAD_PRIORITY_DEFAULT

    public func getShutdownWait(): Int64 {
        return this.shutdownWait
    }

    public func setShutdownWait(shutdownWait: Int64) {
        this.shutdownWait = shutdownWait
    }

    public func getEventHandlers(): ArrayList<SyslogServerEventHandlerIF> {
        return this.eventHandlers
    }

    public func addEventHandler(eventHandler: SyslogServerEventHandlerIF) {
        this.eventHandlers.append(eventHandler)
    }

    public func insertEventHandler(pos: Int64, eventHandler: SyslogServerEventHandlerIF) {
        this.eventHandlers.insert(pos, eventHandler)
    }

    public func removeEventHandler(eventHandler: SyslogServerEventHandlerIF) {
        for (i in 0..eventHandlers.size) {
            if (TypeInfo.of(eventHandlers[i]) == TypeInfo.of(eventHandler)) {
                this.eventHandlers.remove(i)
                break
            }
        }
    }

    public func removeAllEventHandlers() {
        this.eventHandlers.clear()
    }

    public func isUseStructuredData(): Bool {
        return useStructuredData
    }

    public func setUseStructuredData(useStructuredData: Bool) {
        this.useStructuredData = useStructuredData
    }

    public func isUseDaemonThread(): Bool {
        return useDaemonThread
    }

    public func getDateTimeFormatter(): ?DateTimeFormat {
        return dateTimeFormatter
    }

    public func setDateTimeFormatter(dateTimeFormatter: DateTimeFormat) {
        this.dateTimeFormatter = dateTimeFormatter
    }

    public func setUseDaemonThread(useDaemonThread: Bool) {
        this.useDaemonThread = useDaemonThread
    }

    public func getThreadPriority() {
        return threadPriority
    }

    public func setThreadPriority(threadPriority: Int64) {
        this.threadPriority = threadPriority
    }
}
