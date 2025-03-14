

package syslog4cj.impl.unix

import std.unittest.testmacro.*
import std.unittest.*
import syslog4cj.constants.FACILITY_KERN

@When[os != "Windows"]
@Test
class UnixSocketSyslogTest {
    @TestCase
    func testLog() {
        let syslog = UnixSocketSyslog()
        let config = UnixSocketSyslogConfig()
        syslog.initialize("unix", config)
        syslog.debug("syslog4cj test unix socket debug message")
        config.setFacility(FACILITY_KERN)
        syslog.flush()
        syslog.info("syslog4cj test unix socket info message kern")
        syslog.shutdown()
    }
}
