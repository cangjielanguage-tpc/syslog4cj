package syslog4cj

import syslog4cj.server.common.SyslogServerSessionEventHandlerIF
import syslog4cj.server.common.SyslogServerEventHandlerIF
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerEventIF
import syslog4cj.server.common.Session
import syslog4cj.server.SyslogServer
import syslog4cj.server.impl.net.TlsTCPNetSyslogServerConfig
import syslog4cj.impl.net.tcp.tls.TlsTCPNetSyslogConfig
import syslog4cj.server.impl.event.StdOutSyslogServerEventHandler
import std.net.SocketAddress
import std.console.Console
import syslog4cj.constants.*
import std.random.*
import std.console.*
import std.reflect.TypeInfo
import net.tls.*
import std.fs.File
import crypto.x509.X509Certificate

@Test
class SyslogTest {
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
        sleep(Duration.second)

        let syslog = Syslog.getInstance(TCP).getOrThrow()
        syslog.getConfig().setPort(port)
        let random = Random()
        for (_ in 0..3) {
            syslog.info(random.nextInt64().toString())
            sleep(Duration.second)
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
        sleep(Duration.second)

        let syslog = Syslog.getInstance(UDP).getOrThrow()
        syslog.getConfig().setPort(port)
        let random = Random()
        for (_ in 0..3) {
            syslog.info(random.nextInt64().toString())
            sleep(Duration.second)
        }
        syslog.shutdown()
        server.shutdown()
        fu.get()
    }

    @TestCase
    func testTls() {
        let port = 30003u16
        let server = SyslogServer.createInstance("tls", TlsTCPNetSyslogServerConfig("./server.crt", "./server.key")).
            getOrThrow()
        server.getConfig().getOrThrow().addEventHandler(TestOutputEventHandler())
        server.getConfig().getOrThrow().setPort(port)
        let fu = spawn {
            server.run()
            println("down")
        }
        sleep(Duration.second)

        let config = TlsTCPNetSyslogConfig("127.0.0.1", port)

        var tlsConfig = TlsClientConfig()
        tlsConfig.verifyMode = CertificateVerifyMode.CustomCA(
            X509Certificate.decodeFromPem(String.fromUtf8(File.readFrom("./ca.crt"))))
        config.setTlsConfig(tlsConfig)

        let syslog = Syslog.createInstance("tls", config).getOrThrow()
        let random = Random()
        for (_ in 0..3) {
            syslog.info(random.nextInt64().toString())
            sleep(Duration.second)
        }
        syslog.shutdown()
        server.shutdown()
        fu.get()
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
