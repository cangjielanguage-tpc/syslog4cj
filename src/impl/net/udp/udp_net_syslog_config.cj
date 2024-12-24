package syslog4cj.impl.net.udp

import syslog4cj.impl.net.AbstractNetSyslogConfig

public class UDPNetSyslogConfig <: AbstractNetSyslogConfig {
    public override func createNewInstance() {
        return UDPNetSyslog()
    }

    public init() {
        super()
    }

    public init(facility: Int64, host: String, port: UInt16) {
        super(facility, host, port)
    }

    public init(facility: Int64, host: String) {
        super(facility, host)
    }

    public init(facility: Int64) {
        super(facility)
    }

    public init(host: String, port: UInt16) {
        super(host, port)
    }

    public init(host: String) {
        super(host)
    }
}
