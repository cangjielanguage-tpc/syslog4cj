package syslog4cj.impl.message.structured

import std.unittest.testmacro.*
import std.unittest.*
import std.collection.*

@Test
class StructuredSyslogMessageTest {
    @TestCase
    public func testFromString1() {
        let messageStr = "msgId1 [0@0] my message!!"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("msgId1 [0@0] my message!!", message.toString())
        @Assert(-7252625572876387780, message.hashCode())
        @Assert("my message!!", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert(message.getStructuredData().size == 0)
    }

    @TestCase
    public func testFromString1a() {
        let messageStr = "msgId1 [type a=\"[xx\\] xx\"] [first] my message!!"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("msgId1 [type a=\"[xx\\] xx\"] [first] my message!!", message.toString())
        @Assert("[first] my message!!", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert("[xx] xx", message.getStructuredData()["type"]["a"])
    }

    @TestCase
    public func testFromString1b() {
        let messageStr = "msgId1 [type a=\"[xx\\] xx\"] my [second] message!!"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("msgId1 [type a=\"[xx\\] xx\"] my [second] message!!", message.toString())
        @Assert("my [second] message!!", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert("[xx] xx", message.getStructuredData()["type"]["a"])
    }

    @TestCase
    public func testFromString1c() {
        let messageStr = "msgId1 [type a=\"[xx\\] xx\"][value b=\"c\"] my message!! [last]"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("my message!! [last]", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert("[xx] xx", message.getStructuredData()["type"]["a"])
        @Assert("c", message.getStructuredData()["value"]["b"])
    }

    @TestCase
    public func testFromString2() {
        let messageStr = "msgId1 [invalid SD] my message!!"
        try {
            StructuredSyslogMessage.fromString(messageStr)
            @Assert(false)
        } catch (iae: IllegalArgumentException) {
            @Assert("Invalid structured data in syslog message 'msgId1 [invalid SD] my message!!'", iae.message)
        }
    }

    @TestCase
    public func testFromString3() {
        let messageStr = "msgId1 [data1 a=b] my message!!"
        try {
            StructuredSyslogMessage.fromString(messageStr)
            @Assert(false)
        } catch (iae: IllegalArgumentException) {
            @Assert("Invalid structured data in syslog message 'msgId1 [data1 a=b] my message!!'", iae.message)
        }
    }

    @TestCase
    public func testFromString4() {
        let messageStr = "msgId1 [data1 a=\"b] my message!!"
        try {
            StructuredSyslogMessage.fromString(messageStr)
            @Assert(false)
        } catch (iae: IllegalArgumentException) {
            @Assert("Invalid structured data in syslog message 'msgId1 [data1 a=\"b] my message!!'",iae.message)
        }
    }

    @TestCase
    public func testFromString5() {
        let messageStr = "msgId1 [data1 a=b\"] my message!!"
        try {
            StructuredSyslogMessage.fromString(messageStr)
            @Assert(false)
        } catch (iae: IllegalArgumentException) {
            @Assert("Invalid structured data in syslog message 'msgId1 [data1 a=b\"] my message!!'",iae.message)
        }
    }

    @TestCase
    public func testFromString6() {
        let messageStr = "msgId1 [data1 a=\"b\"] my message!!"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("my message!!", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert(message.getStructuredData().size == 1)
        @Assert(message.getStructuredData()["data1"].size == 1)
        @Assert("b", message.getStructuredData()["data1"]["a"])
    }

    @TestCase
    public func testFromString7() {
        let messageStr = "msgId1 [data1 a=\"b\"][data2 a=\"b\" x1=\"c1\" n2=\"f5\"] my message!!"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("my message!!", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert(message.getStructuredData().size == 2)
        @Assert(message.getStructuredData()["data1"].size == 1)
        @Assert(message.getStructuredData()["data2"].size == 3)
        @Assert("b", message.getStructuredData()["data1"]["a"])
        @Assert("b", message.getStructuredData()["data2"]["a"])
        @Assert("c1", message.getStructuredData()["data2"]["x1"])
        @Assert("f5", message.getStructuredData()["data2"]["n2"])
    }

    @TestCase
    public func testCreateMessage1() {
        let message: StructuredSyslogMessage = StructuredSyslogMessage("msgId", "", None, "")
        @Assert("msgId [0@0]", message.createMessage())
    }

    @TestCase
    public func testCreateMessage2() {
        let message: StructuredSyslogMessage = StructuredSyslogMessage("msgId", "", None, "my message")
        @Assert("msgId [0@0] my message", message.createMessage())
    }

    @TestCase
    public func testCreateMessage3() {
        let message: StructuredSyslogMessage = StructuredSyslogMessage("msgId", "",
            HashMap<String, HashMap<String, String>>(), "my message")
        @Assert("msgId [0@0] my message", message.createMessage())
    }

    @TestCase
    public func testCreateMessage4() {
        let map = HashMap<String, HashMap<String, String>>()
        let message: StructuredSyslogMessage = StructuredSyslogMessage("msgId", "", map, "my message")
        @Assert("msgId [0@0] my message", message.createMessage())
    }

    @TestCase
    public func testMessageWithTwoDashes() {
        let messageStr = "msgId1 [data1 a=\"b\"] - - TEST"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)

        @Assert("- - TEST", message.getMessage())
        @Assert("msgId1", message.getMessageId())
        @Assert(message.getStructuredData().size == 1)
        @Assert(message.getStructuredData()["data1"].size == 1)
        @Assert("b", message.getStructuredData()["data1"]["a"])
    }

    @TestCase
    public func testMessageWithoutIdOrStructuredData() {
        let messageStr = "- - TEST"
        let message: StructuredSyslogMessage = StructuredSyslogMessage.fromString(messageStr)
        @Assert("TEST", message.getMessage())
        @Assert(message.getMessageId(), "")
        @Assert(message.getStructuredData().isEmpty())
    }

    @TestCase
    public func testHashcode() {
        let message1 = StructuredSyslogMessage.fromString("mId [d1 k1=\"v1\"][d2 k1=\"v1\" k2=\"v2\" k3=\"v3\"] msg")
        let message2 = StructuredSyslogMessage.fromString("mId [d1 k1=\"v1\"][d2 k3=\"v3\" k1=\"v1\" k2=\"v2\"] msg")
        let message3 = StructuredSyslogMessage.fromString("mId [d2 k2=\"v2\" k1=\"v1\" k3=\"v3\"][d1 k1=\"v1\"] msg")
        @Assert(message1.hashCode(), message2.hashCode())
        @Assert(message1.hashCode(), message3.hashCode())
        @Assert(message1, message2)
        @Assert(message1, message3)
    }
}
