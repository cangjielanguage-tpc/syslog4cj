package syslog4cj.impl.message.pci

import std.unittest.testmacro.*
import std.unittest.*
import std.posix.gethostname
import std.time.DateTime
import std.collection.HashMap

@Test
class PCISyslogMessageTest {
    @TestCase
    func test() {
        let msg0 = PCISyslogMessage()
        println(msg0.createMessage())

        let msg4 = PCISyslogMessage("admin", "login", "success", "/etc/passwd")
        println(msg4.createMessage())

        let msg5 = PCISyslogMessage("admin", "login", "success", "127.0.0.1", "/etc/passwd")
        println(msg5.createMessage())

        let msg6 = PCISyslogMessage("admin", "login", "2025/03/25", "00:00:00", "success", "/etc/passwd")
        println(msg6.createMessage())

        let msg7 = PCISyslogMessage("admin", "login", "2025/03/25", "00:00:00", "success", "127.0.0.1", "/etc/passwd")
        println(msg7.createMessage())

        msg0.setUserId("admin")
        msg0.setEventType("login")
        msg0.setDate("2025/03/25")
        msg0.setTime("00:00:00")
        msg0.setStatus("success")
        msg0.setOrigination("127.0.0.1")
        msg0.setAffectedResource("/etc/passwd")
        println(msg0.createMessage())

        @Assert(msg0.createMessage(), msg7.createMessage())

        msg5.setDate(DateTime.of(year: 2025, month: 3, dayOfMonth: 25))
        @Assert(msg5.createMessage(), msg7.createMessage())
    }

    @TestCase
    func testDateTime() {
        let date = DateTime.of(year: 2025, month: 3, dayOfMonth: 25)
        let msg5 = PCISyslogMessage("admin", "login", date, "success", "/etc/passwd")
        println(msg5.createMessage())

        let msg6 = PCISyslogMessage("admin", "login", date, "success", "127.0.0.1", "/etc/passwd")
        println(msg6.createMessage())
    }

    @TestCase
    func test1() {
        let msg = PCISyslogMessage(
            HashMap(
                [
                    ("userId", "admin"),
                    ("eventType", "login"),
                    ("date", "2025/03/25"),
                    ("time", "00:00:00"),
                    ("status", "success"),
                    ("origination", "127.0.0.1"),
                    ("affectedResource", "/etc/passwd")
                ]
            )
        )
        println(msg.createMessage())

        let msg1 = PCISyslogMessage(msg)
        println(msg1.createMessage())

        @Assert(msg.createMessage(), msg1.createMessage())
    }

    @TestCase
    func testReplace() {
        let msg = PCISyslogMessage("admin 1", "log in", "2025/03/25", "00:00:00", "success ok", "localhost 127.0.0.1",
            "/etc/passwd")
        println(msg.createMessage())
        @Assert(msg.createMessage(), "admin_1 log_in 2025/03/25 00:00:00 success_ok localhost_127.0.0.1 /etc/passwd")
    }
}
