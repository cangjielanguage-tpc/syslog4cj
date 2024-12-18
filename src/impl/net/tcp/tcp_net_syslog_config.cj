package syslog4cj.impl.net.tcp

import syslog4cj.common.SyslogConfigIF

// TODO
public class TCPNetSyslogConfig <: SyslogConfigIF {
    public override func createNewInstance() {
        return TCPNetSyslog()
    }
}
