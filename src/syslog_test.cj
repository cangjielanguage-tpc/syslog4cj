package syslog4cj

import syslog4cj.constants.*

@Test
class SyslogTest {
    @TestCase
    func testTcp() {
        let syslog = Syslog.getInstance(TCP).getOrThrow()
        println(syslog.getProtocol())
    }
}
