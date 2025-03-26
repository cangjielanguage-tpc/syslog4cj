package syslog4cj.impl.message.modifier.hash

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.common.*
import syslog4cj.Syslog

@Test
class MacSyslogMessageModifierTest {
    @TestCase
    func test() {
        let message = "test"
        let key = "MDEyMzQ1Njc="
        let syslog = Syslog.getInstance("UDP").getOrThrow()

        func test(modifier: HashSyslogMessageModifier, expect: String) {
            let result = modifier.modify(syslog, 0, 0, message)
            println(result)
            @Assert(result, expect)
            @Assert(modifier.verify(result))
        }

        test(HashSyslogMessageModifier.createMD5(), "test {CY9rzUYh03PK3k6DJie09g==}")
        test(HashSyslogMessageModifier.createSHA1(), "test {qUqP5cyxm6YcTAhz05Hph5gvu9M=}")
        test(HashSyslogMessageModifier.createSHA160(), "test {qUqP5cyxm6YcTAhz05Hph5gvu9M=}")
        test(HashSyslogMessageModifier.createSHA256(), "test {n4bQgYhMfWWaL+qgxVrQFaO/TxsrC4Is0V1sFbDwCgg=}")
        test(HashSyslogMessageModifier.createSHA384(),
            "test {doQSMg97CqWBL85CjcRwazyuUOAqZMqhangiSb/o78S37xzLEmJV0ZYEff7fF6Cp}")
        test(HashSyslogMessageModifier.createSHA512(),
            "test {7iaw3Ur350mqGo7jwQrpkj9hiYB3Lkc/iBml1JQODbJ6wYX4oOHV+E+IvIh/1nsUNzLDBMxfqa2Ob1f1ACio/w==}")
    }
}
