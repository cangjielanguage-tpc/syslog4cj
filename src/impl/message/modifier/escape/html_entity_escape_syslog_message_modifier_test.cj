package syslog4cj.impl.message.modifier.escape

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.common.*
import syslog4cj.Syslog

@Test
class HTMLEntityEscapeSyslogMessageModifierTest {
    @TestCase
    func test() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = HTMLEntityEscapeSyslogMessageModifier.createDefault()
        @Assert("&lt;a href=&#39;www&#39; id=&quot;lnk&quot;&gt;", modifier.modify(syslog, 0, 0, "<a href='www' id=\"lnk\">"))
        @Assert("=&#9;=&#10;==", modifier.modify(syslog, 0, 0, "=\t=\n=\b="))
        @Assert("&#20013;&#25991;", modifier.modify(syslog, 0, 0, "中文"))

        @Assert(modifier.verify("always true"))
    }
}
