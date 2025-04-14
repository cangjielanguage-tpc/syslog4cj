package syslog4cj.server.impl.event

import std.unittest.testmacro.*
import std.unittest.*
import std.collection.*
import std.net.IPv4Address
import std.time.TimeZone
import std.time.DateTimeFormat
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import syslog4cj.constants.FACILITY_LOCAL0
import syslog4cj.constants.LEVEL_INFO
import syslog4cj.constants.LEVEL_ERROR

@Test
class StructuredSyslogMessageTest {
    @TestCase
    public func testMessageWithNulls() {
        let message = "<134>1 2012-07-25T21:32:08+00:00 some-server.some.domain noprog qtp583592918-80437 95d42b22c48e4eadb59e61a182c102d4 [l@2 si=\"some-server-s4\" sc=\"/a/b-c/d\" ip=\"1.2.3.4\" m=\"GET\" u=\"http://1.2.3.4:8081/path/PATH:12345/path\" q=\"source=SERVICE\" rc=\"200\" t=\"12\"][co@2 auth-cookie=\"jskldjskldjasskljlaskjas\"][rs@2 some-header=\"4054630f-8d31-457c-b1ff-2f2b465d69ef\"] nomsg"
        let ev: StructuredSyslogServerEvent = StructuredSyslogServerEvent(message, IPv4Address.localhost)
        let msg: StructuredSyslogMessage = ev.getStructuredMessage()
        @Assert("95d42b22c48e4eadb59e61a182c102d4", msg.getMessageId())
        @Assert(msg.getStructuredData().isEmpty(), false)
        @Assert(msg.getStructuredData()["l@2"].isEmpty(), false)
        @Assert("/a/b-c/d", msg.getStructuredData()["l@2"]["sc"])
    }

    @TestCase
    public func testMessageWithEmptyStruct() {
        let message = "<134>1 2012-07-25T21:32:08+00:00 some-server.some.domain noprog qtp583592918-80437 95d42b22c48e4eadb59e61a182c102d4 [l@2][a@3 a=\"b\\\"c\"]"
        let ev: StructuredSyslogServerEvent = StructuredSyslogServerEvent(message, IPv4Address.localhost)
        let msg: StructuredSyslogMessage = ev.getStructuredMessage()
        @Assert("95d42b22c48e4eadb59e61a182c102d4", msg.getMessageId())
        @Assert(msg.getStructuredData().isEmpty(), false)
        @Assert(msg.getStructuredData().get("l@2").isSome())
        @Assert(msg.getStructuredData()["a@3"].isEmpty(), false)
        @Assert("b\"c", msg.getStructuredData()["a@3"]["a"])
    }

    @TestCase
    public func testMessageWithSpace() {
        let message = "<134>1 2012-07-25T21:32:08+00:00 some-server.some.domain noprog qtp583592918-80437 95d42b22c48e4eadb59e61a182c102d4 [rh@12345 xxx=\"hell0 7|133454|00022f444ad7fe10ef5d0d536ae879f1\"]'"
        let ev: StructuredSyslogServerEvent = StructuredSyslogServerEvent(message, IPv4Address.localhost)
        let msg: StructuredSyslogMessage = ev.getStructuredMessage()
        @Assert(msg.getStructuredData()["rh@12345"].isEmpty(), false)
        @Assert("hell0 7|133454|00022f444ad7fe10ef5d0d536ae879f1",
            msg.getStructuredData()["rh@12345"]["xxx"])
    }

    @TestCase
    public func testMessagesIssue13() {
        let rfc3164Events = ArrayList<String>()
        rfc3164Events.append(
            "<4>Jun 20 11:59:57 xiaoleidouglas kernel: [ 357.266774] [UFW BLOCK] IN=enp9s0 OUT=enp9s0 MAC=01:2e:12:49:87:2b:01:36:1b:38:ad:80:08:50 SRC=289.15.121.109 DST=110.67.112.10 LEN=52 TOS=0x00 PREC=0x00 TTL=47 ID=43803 DF PROTO=TCP SPT=39693 DPT=23"
        )
        rfc3164Events.append(
            "<30>Jun 21 00:35:33 xiaoleidouglas dhclient[7445]: bound to 289.15.121.109 -- renewal in 1189 seconds.")
        rfc3164Events.append(
            "<29>Jun 21 00:35:33 xiaoleidouglas dbus[775]: [system] Successfully activated service 'org.freedesktop.nm_dispatcher'"
        )
        rfc3164Events.append("<86>Jun 21 00:35:39 xiaoleidouglas compiz: gkr-pam: unlocked login keyring")

        let rfc5424Events = ArrayList<String>()
        rfc5424Events.append(
            "<4>1 2016-06-21T15:27:15+08:00 xiaoleidouglas kernel - - - [ 3132.531409] [UFW BLOCK] IN=enp9s0 OUT= MAC=01:2e:12:49:87:2b:01:36:1b:38:ad:80:08:50 SRC=219.15.121.109 DST=219.15.121.109 LEN=32 TOS=0x00 PREC=0x00 TTL=1 ID=0 PROTO=2"
        )
        rfc5424Events.append(
            "<30>1 2016-06-21T15:27:27+08:00 xiaoleidouglas dhclient 1641 - -  DHCPREQUEST of 219.15.121.109 on wlp3s0 to 219.15.121.109 port 67 (xid=0x327a7f27)"
        )
        rfc5424Events.append(
            "<6>1 2016-06-21T15:27:27+08:00 xiaoleidouglas NetworkManager 810 - -  <info>  [1466494047.6728]   address 219.15.121.109"
        )

        for (message in rfc3164Events) {
            let event = SyslogServerEvent.createSyslogServerEvent(message, IPv4Address.localhost)
            event.parse()
            @Assert("xiaoleidouglas", event.getHost())
        }

        for (message in rfc5424Events) {
            let event: StructuredSyslogServerEvent = StructuredSyslogServerEvent(message, IPv4Address.localhost)
            @Assert("xiaoleidouglas", event.getHost())
            let msg: StructuredSyslogMessage = event.getStructuredMessage()
            @Assert(msg.getStructuredData().isEmpty())
        }
    }

    @TestCase
    public func testStructuredSyslogServerEvent(){
        let message = "<134>1 2012-07-25T21:32:08+00:00 some-server.some.domain noprog qtp583592918-80437 95d42b22c48e4eadb59e61a182c102d4 [l@2 si=\"some-server-s4\" sc=\"/a/b-c/d\" ip=\"1.2.3.4\" m=\"GET\" u=\"http://1.2.3.4:8081/path/PATH:12345/path\" q=\"source=SERVICE\" rc=\"200\" t=\"12\"][co@2 auth-cookie=\"jskldjskldjasskljlaskjas\"][rs@2 some-header=\"4054630f-8d31-457c-b1ff-2f2b465d69ef\"] nomsg"
        let ev: StructuredSyslogServerEvent = StructuredSyslogServerEvent(message.toArray(),message.size, IPv4Address.localhost,TimeZone.Local)
        let change_message="<12> changemessgae"

        @Assert(ev.getFacility(),FACILITY_LOCAL0)
        @Assert(ev.getLevel(),LEVEL_INFO)
        @Assert(ev.getRaw(),message.toArray())
        @Assert(ev.getRawLength(),message.size)
        @Assert(ev.getHost(),"some-server.some.domain")
        @Assert(ev.getApplicationName(),"noprog")
        @Assert(ev.isHostStrippedFromMessage(),false)
        @Assert(ev.getProcessId(),"qtp583592918-80437")

        ev.setDateTimeFormatter(DateTimeFormat.RFC3339.format)
        ev.setLevel(LEVEL_ERROR)
        ev.setHost("changehost")
        ev.setMessage(change_message)

        @Assert(ev.getDateTimeFormatter().format,DateTimeFormat.RFC3339.format)
        @Assert(ev.getLevel(),LEVEL_ERROR)
        @Assert(ev.getHost(),"changehost")
        @Assert(ev.getMessage(),change_message)


    }
}
