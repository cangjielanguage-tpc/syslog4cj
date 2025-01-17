package syslog4cj

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.net.tcp.TCPNetSyslogConfig
import syslog4cj.impl.net.udp.UDPNetSyslogConfig
import syslog4cj.constants.*
import std.collection.HashMap
import std.sync.ReentrantMutex
@When[os != "Windows"]
import syslog4cj.impl.unix.*
@When[os != "Windows"]
import syslog4cj.impl.unix.socket.*

/**
 * 提供单例的Syslog客户端实现
 */
public class Syslog {
    private static let lock = ReentrantMutex()

    private static let instances = HashMap<String, SyslogIF>()
    private static let instancesLock = ReentrantMutex()

    static init() {
        initialize()
    }

    /**
     * 初始化Syslog实例
     */
    public static func initialize(): Unit {
        synchronized(lock) {
            createInstance(UDP, UDPNetSyslogConfig())
            createInstance(TCP, TCPNetSyslogConfig())
            initUnix()
        }
    }

    /**
     * 初始化Unix相关的Syslog实例
     */
    @When[os != "Windows"]
    private static func initUnix(): Unit {
        createInstance(UNIX_SYSLOG, UnixSyslogConfig())
        createInstance(UNIX_SOCKET, UnixSocketSyslogConfig())
    }

    @When[os == "Windows"]
    private static func initUnix(): Unit {}

    /**
     * 获取指定协议的Syslog实例
     * @param protocol 协议名称
     * @return 对应的Syslog实例
     * @throws SyslogRuntimeException 如果实例不存在
     */
    public static func getInstance(protocol: String): ?SyslogIF {
        let _protocol = protocol.toAsciiLower()

        if (instances.contains(_protocol)) {
            return instances[_protocol]
        }

        let sb = StringBuilder(
            'Syslog protocol "${_protocol}" not defined; call createSyslogInstance(protocol,config) first')

        if (instances.size > 0) {
            sb.append(" or use one of the following instances: ")
            for ((protocol, syslog) in instances) {
                sb.append(_protocol)
                sb.append(" ")
            }
        }

        throw SyslogRuntimeException(sb.toString())

        return None
    }

    /**
     * 创建指定协议的Syslog实例
     * @param protocol 协议名称
     * @param config 配置对象
     * @return 创建的Syslog实例
     */
    public static func createInstance(protocol: String, config: SyslogConfigIF): ?SyslogIF {
        if (protocol.trimAscii() == "") {
            return None
        }

        let _protocol = protocol.toAsciiLower()

        synchronized(instancesLock) {
            let syslog: SyslogIF = config.createNewInstance()
            syslog.initialize(_protocol, config)
            instances.put(_protocol, syslog)
            return syslog
        }
    }

    /**
     * 检查指定协议的Syslog实例是否存在
     * @param protocol 协议名称
     * @return 是否存在
     */
    public static func exists(protocol: String) {
        return instances.contains(protocol)
    }

    /**
     * 关闭所有Syslog实例
     */
    public static func shutdown() {
        synchronized(lock) {
            for ((protocol, syslog) in instances) {
                syslog.shutdown()
            }

            instances.clear()
        }
    }

    /**
     * 销毁指定协议的Syslog实例
     * @param protocol 协议名称
     */
    public static func destroyInstance(protocol: String) {
        synchronized(lock) {
            let _protocol = protocol.toAsciiLower()
            if (instances.contains(_protocol)) {
                let syslog = instances[_protocol]
                try {
                    syslog.shutdown()
                } finally {
                    instances.remove(_protocol)
                }
            }
        }
    }

    /**
     * 销毁指定的Syslog实例
     * @param syslog Syslog实例
     */
    public static func destroyInstance(syslog: SyslogIF) {
        destroyInstance(syslog.getProtocol())
    }
}
