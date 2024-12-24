package syslog4cj.impl

import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import std.collection.ArrayList

public interface AbstractSyslogConfigIF <: SyslogConfigIF {

    // public Class getSyslogWriterClass()

    func createSyslogWriter(): ?AbstractSyslogWriter

    func getBackLogHandlers(): ArrayList<SyslogBackLogHandlerIF>

    func getMessageModifiers(): ArrayList<SyslogMessageModifierIF>

    func getSplitMessageBeginText(): Array<Byte>

    func setSplitMessageBeginText(beginText: Array<Byte>): Unit

    func getSplitMessageEndText(): Array<Byte>

    func setSplitMessageEndText(endText: Array<Byte>): Unit

    func isThreaded(): Bool

    func setThreaded(threaded: Bool): Unit

    func getThreadLoopInterval(): Duration

    func setThreadLoopInterval(threadLoopInterval: Int64): Unit

    func getMaxShutdownWait(): Int64

    func setMaxShutdownWait(maxShutdownWait: Int64): Unit

    func getWriteRetries(): Int64

    func setWriteRetries(writeRetries: Int64): Unit

    func getMaxQueueSize(): Int64

    func setMaxQueueSize(maxQueueSize: Int64): Unit
}
