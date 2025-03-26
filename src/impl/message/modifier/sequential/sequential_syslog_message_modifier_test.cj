package syslog4cj.impl.message.modifier.sequential

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.common.*
import syslog4cj.Syslog

@Test
class SequentialSyslogMessageModifierTest {
    @TestCase
    func test() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = SequentialSyslogMessageModifier.createDefault()
        let message = "test"
        @Assert("${message} #0000", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #0001", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #0002", modifier.modify(syslog, 0, 0, message))

        @Assert("${message} #0000", modifier.modify(syslog, 0, 1, message))
        @Assert("${message} #0001", modifier.modify(syslog, 0, 1, message))
        @Assert("${message} #0002", modifier.modify(syslog, 0, 1, message))

        modifier.getConfig().getOrThrow().setPadChar("-")
        @Assert("${message} #---3", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #---3", modifier.modify(syslog, 0, 1, message))

        modifier.setNextSequence(0, 128)
        @Assert("${message} #-128", modifier.modify(syslog, 0, 0, message))

        @Assert(modifier.verify("always true"))
    }

    @TestCase
    func test1() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = SequentialSyslogMessageModifier.createDefault()
        let message = "test"

        let config = modifier.getConfig().getOrThrow()
        config.setLastNumber(3)
        @Assert("${message} #0", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #1", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #2", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #3", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #0", modifier.modify(syslog, 0, 0, message))
    }

    @TestCase
    func test2() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let modifier = SequentialSyslogMessageModifier.createDefault()
        let message = "test"
        let config = modifier.getConfig().getOrThrow()
        config.setUsePadding(false)
        @Assert("${message} #0", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #1", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #2", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #3", modifier.modify(syslog, 0, 0, message))
    }

    @TestCase
    func test3() {
        let syslog = Syslog.getInstance("UDP").getOrThrow()
        let config = SequentialSyslogMessageModifierConfig.createDefault()
        config.setFirstNumber(1001)
        config.setLastNumber(1999)
        let modifier = SequentialSyslogMessageModifier(config)
        let message = "test"
        @Assert("${message} #1001", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #1002", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #1003", modifier.modify(syslog, 0, 0, message))
        @Assert("${message} #1004", modifier.modify(syslog, 0, 0, message))
    }
}
