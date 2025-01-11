package syslog4cj.impl.unix.socket

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.common.SyslogRuntimeException
import std.net.SocketDomain
import std.net.SocketType
import std.net.ProtocolType
import syslog4cj.constants.SYSLOG_SOCKET_FAMILY_DEFAULT
import syslog4cj.constants.SYSLOG_SOCKET_TYPE_DEFAULT
import syslog4cj.constants.SYSLOG_SOCKET_PROTOCOL_DEFAULT
import syslog4cj.constants.SYSLOG_SOCKET_PATH_DEFAULT
import syslog4cj.constants.SOCK_DGRAM
import syslog4cj.constants.SOCK_STREAM
import syslog4cj.constants.AF_UNIX

@When[os != "Windows"]
public class UnixSocketSyslogConfig <: AbstractSyslogConfig {
    protected var `type` = SYSLOG_SOCKET_TYPE_DEFAULT
    protected var domain = SYSLOG_SOCKET_FAMILY_DEFAULT
    protected var protocol = SYSLOG_SOCKET_PROTOCOL_DEFAULT
    protected var path = SYSLOG_SOCKET_PATH_DEFAULT

    public init() {
        // Unix-based socket does not need localName sent
        this.setSendLocalName(false)
        this.setIdent("syslog4cj")
    }

    public init(facility: Int64) {
        this.facility = facility
    }

    public init(facility: Int64, path: String) {
        this.facility = facility
        this.path = path
    }

    public init(path: String) {
        this.path = path
    }

    public override func createNewInstance() {
        return UnixSocketSyslog()
    }

    public override func getHost() {
        return ""
    }

    public override func getPort() {
        return 0u16
    }

    public override func setHost(_: String) {
        throw SyslogRuntimeException("Host not appropriate for class \"UnixSocketSyslogConfig\"")
    }

    public override func setPort(_: UInt16) {
        throw SyslogRuntimeException("Port not appropriate for class \"UnixSocketSyslogConfig\"")
    }

    public func getDomain() {
        return this.domain
    }

    public func getProtocol() {
        return this.protocol
    }

    public func getPath() {
        return this.path
    }

    public func setPath(path: String) {
        this.path = path
    }

    public func getType() {
        return this.`type`
    }

    public override func getMaxQueueSize() {
        return -1
    }

    public override func setMaxQueueSize(_: Int64) {
        throw SyslogRuntimeException("UnixSyslog protocol does not uses a queueing mechanism")
    }
}
