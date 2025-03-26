package syslog4cj.impl.multiple

import std.unittest.*
import std.unittest.testmacro.*
import std.net.*
import std.time.*
import syslog4cj.Syslog
import syslog4cj.constants.*
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import syslog4cj.impl.message.processor.SyslogMessageProcessor
import syslog4cj.impl.AbstractSyslog
import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogIF

@Test
class MultipleSyslogTest {
    @TestCase
    func test() {
        let server = spawn {
            let tcp = spawn {
                let s = TcpServerSocket(bindAt: 30005)
                s.bind()
                let socket = s.accept()
                let buf = Array<Byte>(1024, repeat: 0)
                let len = socket.read(buf)
                socket.close()
                s.close()
                println(String.fromUtf8(buf[0..len]))
            }

            let udp = spawn {
                let s = UdpSocket(bindAt: 30006)
                s.bind()
                let buf = Array<Byte>(1024, repeat: 0)
                let (_, len) = s.receiveFrom(buf)
                s.close()
                println(String.fromUtf8(buf[0..len]))
            }
            tcp.get()
            udp.get()
        }

        sleep(Duration.millisecond * 300)
        Syslog.getInstance("tcp").getOrThrow().getConfig().setPort(30005)
        Syslog.getInstance("udp").getOrThrow().getConfig().setPort(30006)

        let multiClient = MultipleSyslog()
        let config = MultipleSyslogConfig(["tcp"])
        config.addProtocol("udp")
        multiClient.initialize("test", config)
        multiClient.info("test multiple")
        multiClient.flush()
        server.get()
        multiClient.shutdown()
        Syslog.shutdown()

        // do nothing
        multiClient.backLog(LEVEL_INFO, "", "")
        multiClient.backLog(LEVEL_INFO, "", SyslogRuntimeException())
        @Assert(multiClient.getProtocol(), "test")
    }

    @TestCase
    func testAlias() {
        Syslog.createInstance("test", AbstractSyslogConfigTestImpl())
        let syslog = (Syslog.getInstance("test").getOrThrow() as AbstractSyslogTestImpl).getOrThrow()
        let multiple = MultipleSyslog()
        multiple.initialize("multiple", MultipleSyslogConfig("test"))

        multiple.debug("test")
        @Assert(syslog.level, LEVEL_DEBUG)
        multiple.info("test")
        @Assert(syslog.level, LEVEL_INFO)
        multiple.notice("test")
        @Assert(syslog.level, LEVEL_NOTICE)
        multiple.warn("test")
        @Assert(syslog.level, LEVEL_WARN)
        multiple.error("test")
        @Assert(syslog.level, LEVEL_ERROR)
        multiple.critical("test")
        @Assert(syslog.level, LEVEL_CRITICAL)
        multiple.alert("test")
        @Assert(syslog.level, LEVEL_ALERT)
        multiple.emergency("test")
        @Assert(syslog.level, LEVEL_EMERGENCY)

        let message = StructuredSyslogMessage("", "", None, "test")
        multiple.debug(message)
        @Assert(syslog.level, LEVEL_DEBUG)
        multiple.info(message)
        @Assert(syslog.level, LEVEL_INFO)
        multiple.notice(message)
        @Assert(syslog.level, LEVEL_NOTICE)
        multiple.warn(message)
        @Assert(syslog.level, LEVEL_WARN)
        multiple.error(message)
        @Assert(syslog.level, LEVEL_ERROR)
        multiple.critical(message)
        @Assert(syslog.level, LEVEL_CRITICAL)
        multiple.alert(message)
        @Assert(syslog.level, LEVEL_ALERT)
        multiple.emergency(message)
        @Assert(syslog.level, LEVEL_EMERGENCY)

        let time = DateTime.of(year: 2025, month: 3, dayOfMonth: 21, timeZone: TimeZone.Local)
        multiple.log(LEVEL_INFO, "test", time)
        multiple.log(LEVEL_INFO, message, time)
    }

    @TestCase
    func testException() {
        let emsg = "MultipleSyslog is an aggregator; please set the individual protocols"
        let multiple = MultipleSyslog()
        try {
            multiple.setMessageProcessor(SyslogMessageProcessor.defaultInstance)
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            @Assert(e.message, emsg)
        }
        try {
            multiple.getMessageProcessor()
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            @Assert(e.message, emsg)
        }
        try {
            multiple.setStructuredMessageProcessor(SyslogMessageProcessor.defaultInstance)
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            @Assert(e.message, emsg)
        }
        try {
            multiple.getStructuredMessageProcessor()
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            @Assert(e.message, emsg)
        }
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
