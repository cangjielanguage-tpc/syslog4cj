package tls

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
import syslog4cj.Syslog
import std.net.SocketAddress
import std.console.Console
import std.random.*
import std.console.*
import std.reflect.TypeInfo
import net.tls.*
import std.fs.File
import crypto.x509.X509Certificate
import std.time.DateTimeFormat

func sleep() {
    sleep(Duration.millisecond * 200)
}

main(): Int64 {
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
    return 0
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