package syslog4cj.impl.unix

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException

@When[os != "Windows"]
public class UnixSyslogConfig <: AbstractSyslogConfig {
    var option = 0

    public UnixSyslogConfig() {
        // Unix-based syslog does not need localName sent
        this.setSendLocalName(false);
    }

    public override func createNewInstance(): SyslogIF {
        return UnixSyslog()
    }

    public override func getHost() {
        return ""
    }

    public override func getPort() {
        return 0u16
    }

    public override func setHost(host: String) {
        throw SyslogRuntimeException("Host not appropriate for class \"UnixSyslogConfig\"");
    }

    public override func setPort(port: UInt16) {
        throw SyslogRuntimeException("Port not appropriate for class \"UnixSyslogConfig\"");
    }

    public func getOption() {
        return this.option;
    }

    public func setOption(option: Int64) {
        this.option = option
    }

    public override func getMaxQueueSize() {
        throw SyslogRuntimeException("UnixSyslog protocol does not uses a queueing mechanism");
    }

    public override func setMaxQueueSize(maxQueueSize: Int64) {
        throw SyslogRuntimeException("UnixSyslog protocol does not uses a queueing mechanism");
    }
}
