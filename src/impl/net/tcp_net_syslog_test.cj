package syslog4cj.impl.net

import std.unittest.*
import std.unittest.testmacro.*
import std.net.*
import std.time.*
import syslog4cj.common.SyslogRuntimeException

@Test
class TCPNetSyslogTest {
    private func startServer(port: UInt16) {
        let server = TcpServerSocket(bindAt: port)
        let fu = spawn {
            server.bind()

            while (true) {
                let socket: TcpSocket
                try {
                    socket = server.accept()
                } catch (se: SocketException) {
                    if (se.message == "Socket is already closed") {
                        break
                    } else {
                        throw se
                    }
                }

                println("accepted ${socket.remoteAddress}")
                spawn {
                    let buf = Array<Byte>(1024, repeat: 0)
                    while (true) {
                        let len = socket.read(buf)
                        if (len == 0) {
                            break
                        }
                        println("${socket.remoteAddress}: ${String.fromUtf8(buf[0..len])}")
                    }
                }
            }
        }
        sleep(Duration.millisecond * 200)

        return (server, fu)
    }

    @TestCase
    func testFreshConnection() {
        let port = 30001u16

        let (server, fu) = startServer(port)

        let syslog = TCPNetSyslog()
        let config = TCPNetSyslogConfig()
        config.setPort(port)
        syslog.initialize("tcp", config)

        let writer = match (syslog.getWriter(true)) {
            case Some(writer: TCPNetSyslogWriter) => writer
            case _ => throw Exception("get writer failed")
        }

        config.setFreshConnectionInterval(1000)

        let s1 = writer.getSocket().getOrThrow()
        let s2 = writer.getSocket().getOrThrow()

        @Assert(s1 == s2)

        sleep(Duration.second)

        let s3 = writer.getSocket().getOrThrow()
        @Assert(s1 != s3)

        syslog.flush()

        sleep(Duration.millisecond * 200)
        server.close()
        fu.get()
    }

    @TestCase
    func testException() {
        let syslog = TCPNetSyslog()
        let config = TCPNetSyslogConfig()
        syslog.initialize("tcp", config)

        let writer = match (syslog.getWriter(true)) {
            case Some(writer: TCPNetSyslogWriter) => writer
            case _ => throw Exception("get writer failed")
        }

        try {
            writer.write("test".toArray())
            @Assert(false)
        } catch (e: SyslogRuntimeException) {
            println(e.toString())
            @Assert(e.message.contains("SocketException") )
        }
    }

    @TestCase
    func testShutdown() {
        let port = 30001u16
        let (server, fu) = startServer(port)
        let syslog = TCPNetSyslog()
        let config = TCPNetSyslogConfig()
        config.setPort(port)
        syslog.initialize("tcp", config)
        config.setMaxShutdownWait(3000)
        spawn {
            while (true) {
                syslog.info("${DateTime.now()}")
                sleep(Duration.millisecond * 500)
            }
        }
        sleep(500 * Duration.millisecond)
        println("shutdown: ${DateTime.now()}")
        syslog.shutdown()
        sleep(Duration.second * 5)
        server.close()
        fu.get()
    }

    @TestCase
    func test() {
        let port = 30001u16
        let (server, fu) = startServer(port)

        let syslog = TCPNetSyslog()
        let config = TCPNetSyslogConfig()
        config.setPort(port)
        config.setPersistentConnection(false)
        config.setUseOctetCounting(true)
        syslog.initialize("tcp", config)

        syslog.info("tset1")
        syslog.info("tset2")
        config.setDelimiterSequence("|")
        syslog.info("tset3")
        syslog.info("tset4")

        sleep(500 * Duration.millisecond)
        syslog.shutdown()
        server.close()
        fu.get()
    }

    @TestCase
    func testQueue() {
        let port = 30001u16
        let (server, fu) = startServer(port)
        let syslog = TCPNetSyslog()
        let config = TCPNetSyslogConfig()
        syslog.initialize("test", config)

        config.setThreadLoopInterval(3000)
        config.setMaxQueueSize(3)

        for (i in 0..5) {
            syslog.info("test")
        }
    }
}
