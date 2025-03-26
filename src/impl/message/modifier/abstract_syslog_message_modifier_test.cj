package syslog4cj.impl.message.modifier

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.common.*
import syslog4cj.Syslog

@Test
class AbstractSyslogMessageModifierTest {
    @TestCase
    func test() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = AbstractSyslogMessageModifierTestImpl()
        let message = "test"

        let result = modifier.modify(syslog, 0, 0, message)
        println(result)
        @Assert(modifier.verify(result))

        modifier.messageModifierConfig.setPrefix("#")
        modifier.messageModifierConfig.setSuffix("")
        let result2 = modifier.modify(syslog, 0, 0, message)
        println(result2)
        @Assert(modifier.verify(result2))
    }
}

class AbstractSyslogMessageModifierTestImpl <: AbstractSyslogMessageModifier {
    private let modifier = "test modifier"

    public init() {
        super(AbstractSyslogMessageModifierConfigTestImpl())
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        return message + " " + messageModifierConfig.getPrefix() + modifier + messageModifierConfig.getSuffix()
    }

    public func verify(message: String, modifier: String): Bool {
        @Assert(modifier == this.modifier)
        return true
    }
}

class AbstractSyslogMessageModifierConfigTestImpl <: AbstractSyslogMessageModifierConfig {}
