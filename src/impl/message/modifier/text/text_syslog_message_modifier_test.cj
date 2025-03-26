package syslog4cj.impl.message.modifier.text

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.common.*
import syslog4cj.Syslog

@Test
class TextSyslogMessageModifierTest {
    @TestCase
    func testPrefix() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = PrefixSyslogMessageModifier()
        let message = "test"
        @Assert(message, modifier.modify(syslog, 0, 0, message))

        modifier.setPrefix("[mod]")
        @Assert("[mod] ${message}", modifier.modify(syslog, 0, 0, message))

        let modifier2 = PrefixSyslogMessageModifier("[mod2]")
        @Assert("[mod2] ${message}", modifier2.modify(syslog, 0, 0, message))

        let modifier3 = PrefixSyslogMessageModifier("[mod3]", "-")
        @Assert("[mod3]-${message}", modifier3.modify(syslog, 0, 0, message))

        @Assert(modifier.verify("always true"))
    }

    @TestCase
    func testStringCase() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let lower = StringCaseSyslogMessageModifier.LOWER
        let upper = StringCaseSyslogMessageModifier.UPPER
        let message = "TeSt"
        @Assert("test", lower.modify(syslog, 0, 0, message))
        @Assert("TEST", upper.modify(syslog, 0, 0, message))

        @Assert(lower.verify("always true"))
        @Assert(upper.verify("always true"))
    }

    @TestCase
    func testSuffix() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = SuffixSyslogMessageModifier()
        let message = "test"
        @Assert(message, modifier.modify(syslog, 0, 0, message))

        modifier.setSuffix("[mod]")
        @Assert("${message} [mod]", modifier.modify(syslog, 0, 0, message))

        let modifier2 = SuffixSyslogMessageModifier("[mod2]")
        @Assert("${message} [mod2]", modifier2.modify(syslog, 0, 0, message))

        let modifier3 = SuffixSyslogMessageModifier("[mod3]", "-")
        @Assert("${message}-[mod3]", modifier3.modify(syslog, 0, 0, message))

        @Assert(modifier.verify("always true"))
    }
}
