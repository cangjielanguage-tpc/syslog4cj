package syslog4cj.impl.unix

import syslog4cj.constants.FACILITY_KERN
import std.unittest.testmacro.*
import std.unittest.*

@When[os != "Windows"]
@Test
class UnixSyslogTest {
    @TestCase
    func testLog() {
        let syslog = UnixSyslog()
        let config = UnixSyslogConfig()
        syslog.initialize("unix", config)
        syslog.debug("syslog4cj test debug message")
        config.setFacility(FACILITY_KERN)
        syslog.info("syslog4cj test info message kern")
        syslog.shutdown()
    }
}
