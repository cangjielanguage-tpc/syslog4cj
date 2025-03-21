package syslog4cj.impl.multiple

import std.unittest.*
import std.unittest.testmacro.*
import syslog4cj.impl.backlog.NullSyslogBackLogHandler
import syslog4cj.impl.message.modifier.text.StringCaseSyslogMessageModifier
import syslog4cj.common.SyslogRuntimeException

@Test
class MultipleSyslogConfigTest {
    @TestCase
    func test() {
        let config = MultipleSyslogConfig()
        config.addProtocol("tcp")
        config.addProtocol("udp")
        @Assert(config.getProtocols().toArray() == ["tcp", "udp"])
        config.removeProtocol("tcp")
        @Assert(config.getProtocols().toArray() == ["udp"])
        config.removeAllProtocols()
        @Assert(config.getProtocols().isEmpty())
        config.addProtocol("tcp")
        @Assert(config.getProtocols().toArray() == ["tcp"])
    }

    @TestCase
    func testException() {
        let config = MultipleSyslogConfig()
        let msg = "MultipleSyslog is an aggregator; please set the individual protocols"
        func testHelper(f: () -> Unit) {
            try {
                f()
                @Assert(false)
            } catch (e: SyslogRuntimeException) {
                @Assert(e.message == msg)
            }
        }
        testHelper {
            config.addBackLogHandler(NullSyslogBackLogHandler())
        }
        testHelper {
            config.addMessageModifier(StringCaseSyslogMessageModifier(0))
        }
        testHelper {
            config.insertBackLogHandler(1, NullSyslogBackLogHandler())
        }
        testHelper {
            config.insertMessageModifier(1, StringCaseSyslogMessageModifier(0))
        }
        testHelper {
            config.removeBackLogHandler(0)
        }
        testHelper {
            config.removeMessageModifier(0)
        }
        testHelper {
            config.removeAllBackLogHandlers()
        }
        testHelper {
            config.removeAllMessageModifiers()
        }
        testHelper {
            config.setFacility(0)
        }
        testHelper {
            config.setHost("localhost")
        }
        testHelper {
            config.setIdent("test")
        }
        testHelper {
            config.setLocalName("test")
        }
        testHelper {
            config.setIncludeIdentInMessageModifier(true)
        }
        testHelper {
            config.setPort(514)
        }
        testHelper {
            config.setSendLocalName(true)
        }
        testHelper {
            config.setSendLocalTimestamp(true)
        }
        testHelper {
            config.setThrowExceptionOnInitialize(true)
        }
        testHelper {
            config.setThrowExceptionOnWrite(true)
        }
        testHelper {
            config.setMaxMessageLength(1024)
        }
        testHelper {
            config.setTruncateMessage(true)
        }
        testHelper {
            config.setUseStructuredData(true)
        }
    }

    @TestCase
    func testGetter() {
        let config = MultipleSyslogConfig()
        config.getHost()
        config.getIdent()
        config.getLocalName()
        config.getPort()
        config.getFacility()
        config.isIncludeIdentInMessageModifier()
        config.isSendLocalName()
        config.isSendLocalTimestamp()
        config.isThrowExceptionOnInitialize()
        config.isThrowExceptionOnWrite()
        config.getMaxMessageLength()
        config.isTruncateMessage()
        config.isUseStructuredData()
    }
}
