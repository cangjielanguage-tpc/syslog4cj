package syslog4cj.impl.net.tcp

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogConfigIF

// TODO
public class TCPNetSyslog <: SyslogIF {
    public override func initialize(protocol: String, config: SyslogConfigIF): Unit {}

    public override func shutdown() {
    }
}
