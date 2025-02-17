package syslog4cj.server.impl.net

import syslog4cj.server.common.SyslogServerConfigIF

public const MAX_ACTIVE_SOCKETS_BEHAVIOR_REJECT: Byte = 1
public const MAX_ACTIVE_SOCKETS_BEHAVIOR_BLOCK: Byte = 0

public interface TCPNetSyslogServerConfigIF <: SyslogServerConfigIF {
    // public static let MAX_ACTIVE_SOCKETS_BEHAVIOR_BLOCK: Byte = 0
    //public static MAX_ACTIVE_SOCKETS_BEHAVIOR_REJECT: Byte = 1

    func getTimeout(): Int64

    func setTimeout(timeout: Int64): Unit

    func getBacklog(): Int64

    func setBacklog(backlog: Int64): Unit

    func getMaxActiveSockets(): Int64

    func setMaxActiveSockets(maxActiveSockets: Int64): Unit

    func getMaxActiveSocketsBehavior(): Byte

    func setMaxActiveSocketsBehavior(maxActiveSocketsBehavior: Byte): Unit
}
