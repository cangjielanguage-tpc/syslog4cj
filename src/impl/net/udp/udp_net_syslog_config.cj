package syslog4cj.impl.net.udp

import syslog4cj.common.SyslogConfigIF

// TODO
public class UDPNetSyslogConfig <: SyslogConfigIF {
    public override func createNewInstance() {
        return UDPNetSyslog()
    }
}
