package syslog4cj.impl.net

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.constants.*

@Test
class NetSyslogConfigTest {
    @TestCase
    func testTCPConfig() {
        let config1 = TCPNetSyslogConfig(FACILITY_USER)
        @Assert(config1.getFacility(), FACILITY_USER)

        let config2 = TCPNetSyslogConfig("127.0.0.1")
        @Assert(config2.getHost(), "127.0.0.1")

        let config3 = TCPNetSyslogConfig(FACILITY_USER, "127.0.0.1")
        @Assert(config3.getFacility(), FACILITY_USER)
        @Assert(config3.getHost(), "127.0.0.1")

        let config4 = TCPNetSyslogConfig("127.0.0.1", 514u16)
        @Assert(config4.getHost(), "127.0.0.1")
        @Assert(config4.getPort(), 514u16)

        let config5 = TCPNetSyslogConfig(FACILITY_USER, "127.0.0.1", 514u16)
        @Assert(config5.getFacility(), FACILITY_USER)
        @Assert(config5.getHost(), "127.0.0.1")
        @Assert(config5.getPort(), 514u16)
    }

    @TestCase
    func testUDPConfig() {
        let config1 = UDPNetSyslogConfig(FACILITY_USER)
        @Assert(config1.getFacility(), FACILITY_USER)

        let config2 = UDPNetSyslogConfig("127.0.0.1")
        @Assert(config2.getHost(), "127.0.0.1")

        let config3 = UDPNetSyslogConfig(FACILITY_USER, "127.0.0.1")
        @Assert(config3.getFacility(), FACILITY_USER)
        @Assert(config3.getHost(), "127.0.0.1")

        let config4 = UDPNetSyslogConfig("127.0.0.1", 514u16)
        @Assert(config4.getHost(), "127.0.0.1")
        @Assert(config4.getPort(), 514u16)

        let config5 = UDPNetSyslogConfig(FACILITY_USER, "127.0.0.1", 514u16)
        @Assert(config5.getFacility(), FACILITY_USER)
        @Assert(config5.getHost(), "127.0.0.1")
        @Assert(config5.getPort(), 514u16)
    }

    @TestCase
    func testTlsConfig() {
        let config1 = TlsTCPNetSyslogConfig(FACILITY_USER)
        @Assert(config1.getFacility(), FACILITY_USER)

        let config2 = TlsTCPNetSyslogConfig("127.0.0.1")
        @Assert(config2.getHost(), "127.0.0.1")

        let config3 = TlsTCPNetSyslogConfig(FACILITY_USER, "127.0.0.1")
        @Assert(config3.getFacility(), FACILITY_USER)
        @Assert(config3.getHost(), "127.0.0.1")

        let config4 = TlsTCPNetSyslogConfig("127.0.0.1", 514u16)
        @Assert(config4.getHost(), "127.0.0.1")
        @Assert(config4.getPort(), 514u16)

        let config5 = TlsTCPNetSyslogConfig(FACILITY_USER, "127.0.0.1", 514u16)
        @Assert(config5.getFacility(), FACILITY_USER)
        @Assert(config5.getHost(), "127.0.0.1")
        @Assert(config5.getPort(), 514u16)
    }
}
