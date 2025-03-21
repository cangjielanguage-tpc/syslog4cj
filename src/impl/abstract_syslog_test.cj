package syslog4cj.impl

import std.unittest.*
import std.unittest.testmacro.*
import std.time.DateTime
import std.time.TimeZone
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogIF
import syslog4cj.constants.*

@Test
class AbstractSyslogTest {
    @TestCase
    func testAlias() {
        let config = AbstractSyslogConfigTestImpl()
        let syslog = AbstractSyslogTestImpl()
        syslog.initialize("test", config)
        syslog.debug("test")
        @Assert(syslog.level, LEVEL_DEBUG)
        syslog.info("test")
        @Assert(syslog.level, LEVEL_INFO)
        syslog.notice("test")
        @Assert(syslog.level, LEVEL_NOTICE)
        syslog.warn("test")
        @Assert(syslog.level, LEVEL_WARN)
        syslog.error("test")
        @Assert(syslog.level, LEVEL_ERROR)
        syslog.critical("test")
        @Assert(syslog.level, LEVEL_CRITICAL)
        syslog.alert("test")
        @Assert(syslog.level, LEVEL_ALERT)
        syslog.emergency("test")
        @Assert(syslog.level, LEVEL_EMERGENCY)

        let message = StructuredSyslogMessage("", "", None, "test")
        syslog.debug(message)
        @Assert(syslog.level, LEVEL_DEBUG)
        syslog.info(message)
        @Assert(syslog.level, LEVEL_INFO)
        syslog.notice(message)
        @Assert(syslog.level, LEVEL_NOTICE)
        syslog.warn(message)
        @Assert(syslog.level, LEVEL_WARN)
        syslog.error(message)
        @Assert(syslog.level, LEVEL_ERROR)
        syslog.critical(message)
        @Assert(syslog.level, LEVEL_CRITICAL)
        syslog.alert(message)
        @Assert(syslog.level, LEVEL_ALERT)
        syslog.emergency(message)
        @Assert(syslog.level, LEVEL_EMERGENCY)

        let time = DateTime.of(year: 2025, month: 3, dayOfMonth: 21, timeZone: TimeZone.Local)
        syslog.log(LEVEL_INFO, "test", time)
        syslog.log(LEVEL_INFO, message, time)
        config.setUseStructuredData(true)
        syslog.log(LEVEL_INFO, "test", time)
        syslog.log(LEVEL_INFO, message, time)
    }

    @TestCase
    func testSplit() {
        let config = AbstractSyslogConfigTestImpl()
        let syslog = AbstractSyslogTestImpl()
        syslog.initialize("test", config)
        config.setLocalName("test")
        config.setMaxMessageLength(36)
        syslog.info("1234567890abcdefghijklmnopqrstuvwxyz")

        config.setSplitMessageBeginText("<--")
        config.setSplitMessageEndText("-->")
        syslog.info("1234567890abcdefghijklmnopqrstuvwxyz")

        config.setSplitMessageBeginText("<==".toArray())
        config.setSplitMessageEndText("==>".toArray())
        syslog.info("1234567890abcdefghijklmnopqrstuvwxyz")
    }

    @TestCase
    func testSuppressException() {
        let config = AbstractSyslogConfigTestImpl()
        let syslog = AbstractSyslogTestImpl()
        syslog.initialize("test", config)

        config.setThrowExceptionOnInitialize(true)
        try {
            syslog.createWriter()
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e)
        }

        config.setThrowExceptionOnInitialize(false)
        syslog.createWriter()

        config.setThrowExceptionOnWrite(true)
        try {
            syslog.info("test throw")
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e)
        }
        config.setThrowExceptionOnWrite(false)
        syslog.info("test throw")
    }
}

class AbstractSyslogTestImpl <: AbstractSyslog {
    public var message: Array<Byte> = []
    public var level: Int64 = -1

    protected func initialize(): Unit {}

    protected func write(level: Int64, message: Array<Byte>): Unit {
        this.level = level
        this.message = message
        if (String.fromUtf8(message).endsWith("test throw")) {
            throw SyslogRuntimeException()
        }
        println(super.getProtocol() + ": " + String.fromUtf8(message))
    }

    public func getWriter(): ?AbstractSyslogWriter {
        return None
    }

    public func returnWriter(syslogWriter: AbstractSyslogWriter): Unit {
    }

    public func flush(): Unit {
    }

    public func shutdown(): Unit {
    }
}

class AbstractSyslogConfigTestImpl <: AbstractSyslogConfig {
    public override func createNewInstance(): SyslogIF {
        return AbstractSyslogTestImpl()
    }

    public override func getHost() {
        return ""
    }

    public override func getPort() {
        return 0u16
    }

    public override func setHost(host: String) {
    }

    public override func setPort(port: UInt16) {
    }

    public override func getMaxQueueSize() {
        return 1
    }

    public override func setMaxQueueSize(maxQueueSize: Int64) {
    }
}
