package syslog4cj.server.impl.net

import syslog4cj.constants.SYSLOG_PORT_DEFAULT
import syslog4cj.server.impl.AbstractSyslogServerConfig

public abstract class AbstractNetSyslogServerConfig <: AbstractSyslogServerConfig {
    protected var host: String = String.empty
    protected var port = SYSLOG_PORT_DEFAULT

    public func getHost(): String {
        return this.host
    }

    public func setHost(host: String) {
        this.host = host
    }

    public func getPort(): UInt16 {
        return this.port
    }

    public func setPort(port: UInt16) {
        this.port = port
    }
}
