package syslog4cj

import syslog4cj.server.common.*
import syslog4cj.server.*
import syslog4cj.server.impl.net.*
import syslog4cj.common.*
import syslog4cj.impl.net.*
import syslog4cj.constants.*
import std.net.SocketAddress
import std.console.Console
import std.random.*
import std.console.*
import std.reflect.TypeInfo
import net.tls.*
import std.fs.File
import crypto.x509.X509Certificate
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
    func testDestory() {
        let tcp = Syslog.getInstance(TCP).getOrThrow()
        Syslog.destroyInstance(tcp)
        @Assert(!Syslog.exists(TCP))

        @Assert(Syslog.exists(UDP))
        Syslog.destroyInstance(UDP)
        @Assert(!Syslog.exists(UDP))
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
