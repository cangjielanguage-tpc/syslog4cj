package syslog4cj.constants

import std.net.SocketDomain
import std.net.SocketType
import std.net.ProtocolType

public let SYSLOG_SOCKET_TYPE_DEFAULT = SocketType.DATAGRAM
public let SYSLOG_SOCKET_DOMAIN_DEFAULT = SocketDomain.UNIX
public let SYSLOG_SOCKET_PROTOCOL_DEFAULT = ProtocolType.Unspecified
public let SYSLOG_SOCKET_PATH_DEFAULT = "/dev/log"
