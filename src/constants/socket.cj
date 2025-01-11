package syslog4cj.constants

import std.net.SocketDomain
import std.net.SocketType
import std.net.ProtocolType

public const AF_UNIX: Int32 = 1
public const SOCK_STREAM: Int32 = 1
public const SOCK_DGRAM: Int32 = 2
public const SYSLOG_SOCKET_TYPE_DEFAULT = SOCK_DGRAM
public const SYSLOG_SOCKET_FAMILY_DEFAULT = AF_UNIX
public const SYSLOG_SOCKET_PROTOCOL_DEFAULT: Int32 = 0
public const SYSLOG_SOCKET_PATH_DEFAULT = "/dev/log"
