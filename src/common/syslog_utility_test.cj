package syslog4cj.common

import std.unittest.*
import std.unittest.testmacro.*
import std.net.IPSocketAddress
import std.net.SocketAddress

@Test
class SyslogUtilityTest {
    @TestCase
    func testFacility() {
        for (f in 0..=23) {
            let fname = SyslogUtility.getFacilityString(f << 3)
            let fvalue = SyslogUtility.getFacility(fname)
            @Assert(f << 3, fvalue)
        }
        @Assert(-1, SyslogUtility.getFacility("aaaa"))
        @Assert("UNKNOWN", SyslogUtility.getFacilityString(333))
    }

    @TestCase
    func testLevel() {
        for (l in -1..=7) {
            let lname = SyslogUtility.getLevelString(l)
            let lvalue = SyslogUtility.getLevel(lname)
            @Assert(l, lvalue)
        }
    }

    @TestCase
    func testGetAddress() {
        let a = SyslogUtility.getInetAddress("localhost")
        @Assert(a.getAddressBytes(), [127u8, 0, 0, 1])

        let b = SyslogUtility.getInetAddress("192.168.0.1")
        @Assert(b.getAddressBytes(), [192u8, 168, 0, 1])

        println("hostname: ${SyslogUtility.getLocalName()}")

        let sa: SocketAddress = IPSocketAddress("192.168.0.1", 514)
        let c = SyslogUtility.getIPAddress(sa)
        @Assert(b,c)
    }
}
