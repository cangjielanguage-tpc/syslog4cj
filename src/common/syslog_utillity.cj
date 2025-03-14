package syslog4cj.common

import syslog4cj.constants.*
import std.net.SocketAddress
import std.net.IPAddress
import std.net.IPSocketAddress
import std.net.IPv4Address

/**
 * 提供了一些通用的工具方法。
 */
public class SyslogUtility {
    /**
     * 获取facility值
     * @param name facility名称
     * @return facility值
     */
    public static func getFacility(name: String) {
        let facilityName = name.trimAscii()

        if ("KERN".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_KERN
        } else if ("USER".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_USER
        } else if ("MAIL".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_MAIL
        } else if ("DAEMON".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_DAEMON
        } else if ("AUTH".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_AUTH
        } else if ("SYSLOG".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_SYSLOG
        } else if ("LPR".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LPR
        } else if ("NEWS".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_NEWS
        } else if ("UUCP".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_UUCP
        } else if ("CRON".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_CRON
        } else if ("AUTHPRIV".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_AUTHPRIV
        } else if ("FTP".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_FTP
        } else if ("NTP".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_NTP
        } else if ("AUDIT".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_AUDIT
        } else if ("ALERT".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_ALERT
        } else if ("CLOCK2".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_CLOCK2
        } else if ("LOCAL0".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL0
        } else if ("LOCAL1".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL1
        } else if ("LOCAL2".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL2
        } else if ("LOCAL3".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL3
        } else if ("LOCAL4".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL4
        } else if ("LOCAL5".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL5
        } else if ("LOCAL6".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL6
        } else if ("LOCAL7".equalsIgnoreAsciiCase(facilityName)) {
            return FACILITY_LOCAL7
        } else {
            return -1
        }
        return 0
    }

    /**
     * 获取指定主机的IP地址
     * @param host 主机名
     * @return IP地址
     * @throws SyslogRuntimeException 如果主机名无法解析
     */
    public static func getInetAddress(host: String): IPAddress {
        let ips = IPAddress.resolve(host)
        if (ips.isEmpty()) {
            throw SyslogRuntimeException("Unknow host ${host}.")
        }
        return ips[0]
    }

    /**
     * 获取本地主机名
     * @return 本地主机名
     */
    public static func getLocalName(): String {
        try {
            return IPv4Address.localhost.hostName ?? SEND_LOCAL_NAME_DEFAULT_VALUE
        } catch (e: UnsupportedException) {
            return SEND_LOCAL_NAME_DEFAULT_VALUE
        }
    }

    /**
     * 获取facility对应的字符串
     * @param syslogFacility facility值
     * @return facility字符串
     */
    public static func getFacilityString(syslogFacility: Int64): String {
        if (FACILITY_KERN == syslogFacility) {
            return "kern"
        } else if (FACILITY_USER == syslogFacility) {
            return "user"
        } else if (FACILITY_MAIL == syslogFacility) {
            return "mail"
        } else if (FACILITY_DAEMON == syslogFacility) {
            return "daemon"
        } else if (FACILITY_AUTH == syslogFacility) {
            return "auth"
        } else if (FACILITY_SYSLOG == syslogFacility) {
            return "syslog"
        } else if (FACILITY_LPR == syslogFacility) {
            return "lpr"
        } else if (FACILITY_NEWS == syslogFacility) {
            return "news"
        } else if (FACILITY_UUCP == syslogFacility) {
            return "uucp"
        } else if (FACILITY_CRON == syslogFacility) {
            return "cron"
        } else if (FACILITY_AUTHPRIV == syslogFacility) {
            return "authpriv"
        } else if (FACILITY_FTP == syslogFacility) {
            return "ftp"
        } else if (FACILITY_NTP == syslogFacility) {
            return "ntp"
        } else if (FACILITY_AUDIT == syslogFacility) {
            return "audit"
        } else if (FACILITY_ALERT == syslogFacility) {
            return "alert"
        } else if (FACILITY_CLOCK2 == syslogFacility) {
            return "clock2"
        } else if (FACILITY_LOCAL0 == syslogFacility) {
            return "local0"
        } else if (FACILITY_LOCAL1 == syslogFacility) {
            return "local1"
        } else if (FACILITY_LOCAL2 == syslogFacility) {
            return "local2"
        } else if (FACILITY_LOCAL3 == syslogFacility) {
            return "local3"
        } else if (FACILITY_LOCAL4 == syslogFacility) {
            return "local4"
        } else if (FACILITY_LOCAL5 == syslogFacility) {
            return "local5"
        } else if (FACILITY_LOCAL6 == syslogFacility) {
            return "local6"
        } else if (FACILITY_LOCAL7 == syslogFacility) {
            return "local7"
        } else {
            return "UNKNOWN"
        }
    }

    /**
     * 获取日志级别对应的值
     * @param levelName 日志级别名称
     * @return 日志级别值
     */
    public static func getLevel(levelName: String) {
        let _levelName = levelName.trimAscii().toAsciiUpper()

        if ("DEBUG" == _levelName) {
            return LEVEL_DEBUG
        } else if ("INFO" == _levelName) {
            return LEVEL_INFO
        } else if ("NOTICE" == _levelName) {
            return LEVEL_NOTICE
        } else if ("WARN" == _levelName) {
            return LEVEL_WARN
        } else if ("ERROR" == _levelName) {
            return LEVEL_ERROR
        } else if ("CRITICAL" == _levelName) {
            return LEVEL_CRITICAL
        } else if ("ALERT" == _levelName) {
            return LEVEL_ALERT
        } else if ("EMERGENCY" == _levelName) {
            return LEVEL_EMERGENCY
        } else {
            return -1
        }
    }

    /**
     * 获取日志级别对应的字符串
     * @param level 日志级别值
     * @return 日志级别字符串
     */
    public static func getLevelString(level: Int64) {
        if (LEVEL_DEBUG == level) {
            return "DEBUG"
        } else if (LEVEL_INFO == level) {
            return "INFO"
        } else if (LEVEL_NOTICE == level) {
            return "NOTICE"
        } else if (LEVEL_WARN == level) {
            return "WARN"
        } else if (LEVEL_ERROR == level) {
            return "ERROR"
        } else if (LEVEL_CRITICAL == level) {
            return "CRITICAL"
        } else if (LEVEL_ALERT == level) {
            return "ALERT"
        } else if (LEVEL_EMERGENCY == level) {
            return "EMERGENCY"
        } else {
            return "UNKNOWN"
        }
    }

    /**
     * 获取SocketAddress中的IP地址
     * @param socketAddress socket地址
     * @return IP地址
     */
    public static func getIPAddress(socketAddress: SocketAddress) {
        return IPSocketAddress.parse(socketAddress.toString()).address
    }
}
