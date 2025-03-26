package syslog4cj.impl.message.modifier.mac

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

        func test(modifier: MacSyslogMessageModifier, expect: String) {
            let result = modifier.modify(syslog, 0, 0, message)
            println(result)
            @Assert(result, expect)
            @Assert(modifier.verify(result))
        }

        test(MacSyslogMessageModifier.createHmacMD5(key), "test {qKsX12qfR+3EfF+Iei3o8A==}")
        test(MacSyslogMessageModifier.createHmacSHA1(key), "test {5mkgmB+DWeDTOb9FWSMPmQNSLnA=}")
        test(MacSyslogMessageModifier.createHmacSHA256(key), "test {Y9yv/AkM4gQ/YB/1mWip+fxU+Kg4rigmnYZazW1eejo=}")
        test(MacSyslogMessageModifier.createHmacSHA512(key),
            "test {WLOqui7x8qFYt8T5qXEEntGvjBr6FY54yf57kNAbpQ5xmx99Nt27NXx3kbW7UpiHXwP4ZMQvlqpIDKlphJA6tg==}")

        let keyBytes = "01234567".toArray()
        test(MacSyslogMessageModifier.createHmacMD5(keyBytes), "test {qKsX12qfR+3EfF+Iei3o8A==}")
        test(MacSyslogMessageModifier.createHmacSHA1(keyBytes), "test {5mkgmB+DWeDTOb9FWSMPmQNSLnA=}")
        test(MacSyslogMessageModifier.createHmacSHA256(keyBytes), "test {Y9yv/AkM4gQ/YB/1mWip+fxU+Kg4rigmnYZazW1eejo=}")
        test(MacSyslogMessageModifier.createHmacSHA512(keyBytes),
            "test {WLOqui7x8qFYt8T5qXEEntGvjBr6FY54yf57kNAbpQ5xmx99Nt27NXx3kbW7UpiHXwP4ZMQvlqpIDKlphJA6tg==}")
    }
}
