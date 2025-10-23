package syslog4cj.constants

import std.net.SocketDomain
import std.net.SocketType
import std.net.ProtocolType

/** 默认套接字类型 */
public let SYSLOG_SOCKET_TYPE_DEFAULT = SocketType.DATAGRAM

/** 默认套接字域） */
public let SYSLOG_SOCKET_DOMAIN_DEFAULT = SocketDomain.UNIX

/** 默认协议类型） */
public let SYSLOG_SOCKET_PROTOCOL_DEFAULT = ProtocolType.Unspecified

/** 默认套接字文件路径 */
public let SYSLOG_SOCKET_PATH_DEFAULT = "/dev/log"
