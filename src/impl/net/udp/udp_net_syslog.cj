package syslog4cj.impl.net.udp

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogConfigIF

// TODO
public class UDPNetSyslog <: SyslogIF {
    public override func initialize(protocol: String, config: SyslogConfigIF): Unit {}

    public override func shutdown() {
    }
}
