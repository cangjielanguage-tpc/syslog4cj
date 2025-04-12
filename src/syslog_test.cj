package syslog4cj

import syslog4cj.server.common.*
import syslog4cj.server.*
import syslog4cj.server.impl.*
import syslog4cj.server.impl.net.*
import syslog4cj.server.impl.event.*
import syslog4cj.common.*
import syslog4cj.impl.net.*
import syslog4cj.impl.backlog.*
import syslog4cj.constants.*
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import std.net.SocketAddress
import std.console.Console
import std.random.*
import std.console.*
import std.reflect.TypeInfo
import net.tls.*
import std.fs.File
import crypto.x509.X509Certificate
import std.time.DateTimeFormat
import std.unittest.*
import std.unittest.testmacro.*

@Test
class SyslogTest {
    private func sleep() {
        sleep(Duration.millisecond * 200)
    }

    @TestCase
    func testTcp() {
        let port = 30001u16
        let server = SyslogServer.getInstance(TCP).getOrThrow()
        server.getConfig().getOrThrow().addEventHandler(TestOutputEventHandler())
        server.getConfig().getOrThrow().setPort(port)
        let fu = spawn {
            server.run()
            println("down")
        }
        sleep()

        let syslog = Syslog.getInstance(TCP).getOrThrow()
        syslog.getConfig().setPort(port)
        let random = Random()
        for (_ in 0..3) {
            syslog.info(random.nextInt64().toString())
            sleep()
        }
        syslog.shutdown()
        server.shutdown()
        fu.get()
    }

    @TestCase
    func testUdp() {
        let port = 30002u16
        let server = SyslogServer.getInstance(UDP).getOrThrow()
        server.getConfig().getOrThrow().addEventHandler(TestOutputEventHandler())
        server.getConfig().getOrThrow().setPort(port)
        let fu = spawn {
            server.run()
            println("down")
        }
        sleep()

        let syslog = Syslog.getInstance(UDP).getOrThrow()
        syslog.getConfig().setPort(port)
        let random = Random()
        for (_ in 0..3) {
            syslog.info(random.nextInt64().toString())
            sleep()
        }
        syslog.shutdown()
        server.shutdown()
        fu.get()
    }

    @TestCase
    func testTls() {
        let port = 30003u16
        let server = SyslogServer
            .createInstance("tls", TlsTCPNetSyslogServerConfig("./server.crt", "./server.key"))
            .getOrThrow()
        server.getConfig().getOrThrow().addEventHandler(TestOutputEventHandler())
        server.getConfig().getOrThrow().setPort(port)
        let fu = spawn {
            server.run()
            println("down")
        }
        sleep()

        let config = TlsTCPNetSyslogConfig("127.0.0.1", port)

        var tlsConfig = TlsClientConfig()
        tlsConfig.verifyMode = CertificateVerifyMode.CustomCA(
            X509Certificate.decodeFromPem(String.fromUtf8(File.readFrom("./ca.crt"))))
        config.setTlsConfig(tlsConfig)

        let syslog = Syslog.createInstance("tls", config).getOrThrow()
        let random = Random()
        for (_ in 0..3) {
            syslog.info(random.nextInt64().toString())
            sleep()
        }
        syslog.shutdown()
        server.shutdown()
        fu.get()
    }

    @TestCase
    func testSuppressException() {
        Syslog.setSuppressRuntimeExceptions(true)
        @Assert(Syslog.getInstance("").isNone())
        @Assert(Syslog.getInstance("aaaaaa").isNone())

        Syslog.setSuppressRuntimeExceptions(false)
        try {
            Syslog.getInstance("")
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e)
        }
        try {
            Syslog.getInstance("aaaaaa")
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e)
        }

        try {
            Syslog.createInstance("", TCPNetSyslogConfig())
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e)
        }

        try {
            Syslog.createInstance(TCP, TCPNetSyslogConfig())
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e)
        }
    }

    @TestCase
    func testbacklog() {
        let port = 30004u16
        let syslog = (Syslog.getInstance(UDP).getOrThrow() as UDPNetSyslog).getOrThrow()
        let syslog_config = syslog.getConfig()
        syslog_config.setPort(port)
        @Assert(syslog.getConfig().getPort(),port)
        @Assert(syslog.getProtocol(),"udp")

        var sysloghandler_array = syslog_config.getBackLogHandlers()
        @Assert(sysloghandler_array.size,1)
        @Assert(TypeInfo.of(sysloghandler_array[0]),TypeInfo.of(StdErrSyslogBackLogHandler()))

        try {
            throw SyslogRuntimeException("Test:Test raw backLogHandler StdErrSyslogBackLogHandler.")
        } catch (i: Exception) {
            syslog.backLog(SyslogUtility.getLevel("LEVEL_DEBUG"), "Test StdErrSyslogBackLogHandler.", i)
        }
        syslog.setBackLogStatus(false)

        var syslog_handler = SyslogBackLogHandler(syslog)
        var stdout_handler = StdOutSyslogBackLogHandler()
        var null_handler = NullSyslogBackLogHandler()
        syslog_config.addBackLogHandler(StdErrSyslogBackLogHandler())
        syslog_config.addBackLogHandler(null_handler)
        syslog_config.insertBackLogHandler(0, stdout_handler)
        syslog_config.removeBackLogHandler(1)
        var handlers: Array<SyslogBackLogHandlerIF> = [syslog_handler, stdout_handler, null_handler]
        sysloghandler_array = syslog_config.getBackLogHandlers()

        try {
            throw SyslogRuntimeException("Test:Test handle backLogHandler and StdOutSyslogBackLogHandler.")
        } catch (i: Exception) {
            syslog.backLog(SyslogUtility.getLevel("LEVEL_DEBUG"), "Test StdOutSyslogBackLogHandler.", i)
        }
        syslog.setBackLogStatus(false)

        syslog_config.insertBackLogHandler(0, syslog_handler)
        try {
            syslog.backLog(SyslogUtility.getLevel("LEVEL_DEBUG"), "Test SyslogBackLogHandler.",
                SyslogRuntimeException("Test:Test SyslogBackLogHandler."))
        } catch (i: Exception) {
            println(i.toString())
        }
        for (i in 0..sysloghandler_array.size) {
            @Assert(TypeInfo.of(sysloghandler_array[i]),TypeInfo.of(handlers[i]))
        }
    }

    @TestCase
    func testDestory() {
        let tcp = Syslog.getInstance(TCP).getOrThrow()
        Syslog.destroyInstance(tcp)
        @Assert(!Syslog.exists(TCP))

        @Assert(Syslog.exists(UDP))
        Syslog.destroyInstance(UDP)
        @Assert(!Syslog.exists(UDP))
    }

    @TestCase
    func testSyslogServer() {
        @Assert(SyslogServer.exists(TCP),true)
        @Assert(SyslogServer.exists(UDP),true)

        SyslogServer.destroyInstance(TCP)
        @AssertThrows[SyslogRuntimeException](SyslogServer.destroyInstance(TCP))

        @Assert(SyslogServer.getSuppressRuntimeExceptions(),false)
        SyslogServer.setSuppressRuntimeExceptions(true)
        @Assert(SyslogServer.getSuppressRuntimeExceptions(),true)
        SyslogServer.setSuppressRuntimeExceptions(false)

        SyslogServer.shutdown()
        @Assert(SyslogServer.exists(UDP),false)
        @Assert(SyslogServer.exists(TCP),false)
    }

    @TestCase
    func testUdpServer() {
        var port = 30005u16
        var host = "127.0.0.1"
        Syslog.initialize()

        var testudpserverconfig = UDPNetSyslogServerConfig(host, port)
        @Assert(testudpserverconfig.getMaxMessageSize(),SYSLOG_BUFFER_SIZE)
        testudpserverconfig.setMaxMessageSize(512)
        @Assert(testudpserverconfig.getMaxMessageSize(),512)

        testudpserverconfig.insertEventHandler(0, StdOutSyslogServerEventHandler())
        var server = SyslogServer.createThreadedInstance(UDP, testudpserverconfig)
        var server_fur = server.getThread().getOrThrow()
        sleep(Duration.millisecond * 200)

        @Assert(server.getProtocol(),UDP)

        let syslog = Syslog.getInstance(UDP).getOrThrow()
        syslog.getConfig().setPort(port)
        syslog.info("test StdOutSyslogServerEventHandler.")
        sleep()

        syslog.shutdown()
        server.shutdown()

        server_fur.get()

        testudpserverconfig.removeAllEventHandlers()
        @Assert(testudpserverconfig.getEventHandlers().size,0)
        SyslogServer.destroyInstance(server)
        @Assert(SyslogServer.exists(UDP),false)
    }

    @TestCase
    func testTcpServerConfig() {
        var port = 30006u16
        var host = "127.0.0.1"

        SyslogServer.shutdown()
        @AssertThrows[SyslogRuntimeException](SyslogServer.getInstance(TCP))

        var testtcpserverconfig = TCPNetSyslogServerConfig(port)
        testtcpserverconfig.setHost(host)
        testtcpserverconfig.addEventHandler(TestOutputEventHandler())
        testtcpserverconfig.addEventHandler(testSyslogServerSessionlessEventHandlerIF())
        testtcpserverconfig.setTimeout(1000)
        testtcpserverconfig.setMaxActiveSockets(3)
        testtcpserverconfig.setMaxActiveSocketsBehavior(1)
        testtcpserverconfig.setShutdownWait(100)
        testtcpserverconfig.setUseStructuredData(true)
        testtcpserverconfig.setDateTimeFormatter(DateTimeFormat.of(SYSLOG_DATEFORMAT_STRUCTURED))

        var server = SyslogServer.createThreadedInstance(TCP, testtcpserverconfig)
        var server_fur = server.getThread().getOrThrow()
        let syslog = Syslog.getInstance(TCP).getOrThrow()
        syslog.getConfig().setPort(port)

        var server_config = (server.getConfig().getOrThrow() as TCPNetSyslogServerConfig).getOrThrow()
        @Assert(server_config.getHost(),host)
        @Assert(server_config.getPort(),port)
        @Assert(server_config.getTimeout(),1000)
        @Assert(server_config.getMaxActiveSockets(),3)
        @Assert(server_config.getMaxActiveSocketsBehavior(),1)
        @Assert(server_config.getShutdownWait(),100)
        @Assert(server_config.isUseStructuredData(),true)
        var getDateTime = server_config.getDateTimeFormatter().getOrThrow().format
        @Assert(getDateTime,SYSLOG_DATEFORMAT_STRUCTURED)

        let structmessage = StructuredSyslogMessage("", "", None, "test")
        syslog.info(structmessage)
        sleep()

        syslog.shutdown()
        server.shutdown()

        server_fur.get()
        SyslogServer.shutdown()
        testtcpserverconfig.removeEventHandler(TestOutputEventHandler())
        @Assert(testtcpserverconfig.getEventHandlers().size,1)
        testtcpserverconfig.removeAllEventHandlers()
        @Assert(testtcpserverconfig.getEventHandlers().size,0)
    }

    @TestCase
    func testhandleException() {
        var testSession=Session()
        var addEventhandle=StdOutSyslogServerEventHandler()
        var addstring="first"
        testSession.setAttribute(addstring,addEventhandle)
        testSession.getAttribute(addstring).getOrThrow()
        
        SyslogServer.initialize()
        let port = 30007u16
        let server = SyslogServer.getInstance(UDP).getOrThrow()
        server.getConfig().getOrThrow().addEventHandler(testSyslogServerSessionlessEventHandlerIF())
        server.getConfig().getOrThrow().addEventHandler(StdOutSyslogServerEventHandler())
        server.getConfig().getOrThrow().setPort(port)

        AbstractSyslogServer.handleException(testSession,server,None, SyslogRuntimeException("testhandleException."))
        testSession.removeAttribute(addstring) 
    }
}

class TestOutputEventHandler <: SyslogServerSessionEventHandlerIF {
    public override func sessionOpened(session: Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress): Unit {
        println("open:${socketAddress}")
    }

    public override func event(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        event: SyslogServerEventIF): Unit {
        print("event:")
        println(event.getMessage())
    }

    public override func exception(session: ?Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        exception: Exception): Unit {
        println("exception: ${exception}")
        exception.printStackTrace()
        @Expect(false)
    }

    public override func sessionClosed(session: Session, syslogServer: SyslogServerIF, socketAddress: ?SocketAddress,
        timeout: Bool): Unit {
        println("close:${socketAddress}")
    }

    public override func initialize(syslogServer: SyslogServerIF): Unit {
        println("initialize:${TypeInfo.of(syslogServer)}")
    }

    public override func destroy(syslogServer: SyslogServerIF): Unit {
        println("destroy:${TypeInfo.of(syslogServer)}")
    }
}

class testSyslogServerSessionlessEventHandlerIF <:SyslogServerSessionlessEventHandlerIF {
    public override func initialize(syslogServer: SyslogServerIF): Unit {
        println("[In testSyslogServerSessionlessEventHandlerIF] initialize:${TypeInfo.of(syslogServer)}")
    }

    public override func destroy(syslogServer: SyslogServerIF): Unit {
        println("[In testSyslogServerSessionlessEventHandlerIF]  destroy:${TypeInfo.of(syslogServer)}")
    }

    public override func event(syslogServer: SyslogServerIF, socketAddress: SocketAddress, event: SyslogServerEventIF): Unit{
        print("[In testSyslogServerSessionlessEventHandlerIF] event:")
        println(event.getMessage())
    }

    public override func exception(syslogServer: SyslogServerIF, socketAddress: ?SocketAddress, exception: Exception): Unit{
        println("[In testSyslogServerSessionlessEventHandlerIF] exception: ${exception}")
    }
}
