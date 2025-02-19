package syslog4cj.server

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.server.common.SyslogServerIF
import syslog4cj.server.common.SyslogServerConfigIF
import syslog4cj.server.impl.net.UDPNetSyslogServerConfig
import syslog4cj.server.impl.net.TCPNetSyslogServerConfig
import syslog4cj.constants.THREAD_LOOP_INTERVAL_DEFAULT
import std.collection.HashMap
import std.net.StreamingSocket
import std.sync.ReentrantMutex
import std.reflect.ClassTypeInfo

/**
 * SyslogServer 用于管理和创建不同协议（如 TCP 或 UDP）的 Syslog 服务器实例。使用单例模式来保证全局只有一个 SyslogServer 的实例。
 */
public class SyslogServer {
    private static var SUPPRESS_RUNTIME_EXCEPTIONS: Bool = false

    private static let mtx = ReentrantMutex()

    protected static var instances: HashMap<String, SyslogServerIF> = HashMap<String, SyslogServerIF>()

    static init() {
        initialize()
    }

    // private SyslogServer() {
    //     //
    // }

    // /**
    // *获取当前syslog库的版本。
    //  * @return 当前syslog库的版本
    //  */
    // public static func getVersion() : String{
    //     return SyslogVersion.VERSION
    // }

    /**
     * 设置是否抑制运行时异常（SyslogRuntimeException）。
     * @param suppress 如果设置为 true，则在遇到异常时不会抛出 SyslogRuntimeException，而是直接返回。如果设置为 false，则会抛出该异常。默认为 false，即抛出异常。
     */
    public static func setSuppressRuntimeExceptions(suppress: Bool) {
        SUPPRESS_RUNTIME_EXCEPTIONS = suppress
    }

    /**
     * 返回当前是否抑制 SyslogRuntimeException 异常的状态。返回 true 或 false。
     * @return 当前是否抑制 SyslogRuntimeException 异常的状态
     */
    public static func getSuppressRuntimeExceptions(): Bool {
        return SUPPRESS_RUNTIME_EXCEPTIONS
    }

    /**
     * 根据 SUPPRESS_RUNTIME_EXCEPTIONS 的值来决定是否抛出 SyslogRuntimeException 异常。
     * 如果 SUPPRESS_RUNTIME_EXCEPTIONS 为 true，则不抛出异常；
     * 如果为 false，则抛出一个新的 SyslogRuntimeException，异常消息为传入的 message。
     * @param message 异常中显示的消息
     * @throws SyslogRuntimeException 运行时异常
     */
    private static func throwRuntimeException(message: String) {
        if (SUPPRESS_RUNTIME_EXCEPTIONS) {
            return;
        } else {
            throw SyslogRuntimeException(message)
        }
    }

    /**
     * 根据传入的协议（如 tcp 或 udp），获取对应的 SyslogServerIF 实例。
     * @param protocol 协议对应字符串
     * @return 如果对应实例已存在于 instances 集合中，则返回该实例；如果不存在，则抛出异常或者返回 None 。
     * @throws SyslogRuntimeException 传入协议对应 SyslogServer 实例不存在，产生运行时异常。
     */
    public static func getInstance(protocol: String): ?SyslogServerIF {
        var syslogProtocol: String = protocol.toAsciiLower()

        if (instances.contains(syslogProtocol)) {
            return instances[syslogProtocol] as SyslogServerIF
        } else {
            throwRuntimeException(
                "SyslogServer instance \"" + syslogProtocol +
                "\" not defined; use \"tcp\" or \"udp\" or call SyslogServer.createInstance(protocol,config) first")
            return None
        }
    }

    /**
     * 获取一个线程化的 SyslogServerIF 实例。
     * @param protocol 协议对应的协议字符串
     * @return 线程化的 SyslogServerIF 实例
     */
    public static func getThreadedInstance(protocol: String): SyslogServerIF {
        var server: SyslogServerIF = getInstance(protocol).getOrThrow();

        if (server.getThread().isNone()) {
            let fur = spawn {
                var server_in: SyslogServerIF = getInstance(protocol).getOrThrow();
                server_in.run()
            }
            fur.thread.name = "SyslogServer: " + protocol
            server.setThread(fur.thread)
        }

        return server
    }

    /**
     * 检查是否已存在指定协议的 SyslogServer 实例。
     * @param protocol 需要检查的协议对应的字符串
     * @return 协议字符串对应实例如果存在，返回 true ;否则，返回 false 。
     */
    public static func exists(protocol: String): Bool {
        if (protocol.isEmpty() || protocol.isAsciiBlank()) {
            return false
        }

        return instances.contains(protocol.toAsciiLower())
    }

    /**
     * 根据传入的协议（如 tcp 或 udp）和 SyslogServerConfigIF 配置创建 SyslogServerIF 实例。
     * @param protocol 协议对应的协议字符串
     * @param config SyslogServerConfigIF 配置
     * @return 创建好的 SyslogServerIF 实例
     * @throws SyslogRuntimeException 创建 SyslogServerIF
     */
    public static func createInstance(protocol: String, config: SyslogServerConfigIF): ?SyslogServerIF {
        if (protocol.isEmpty() || protocol.isAsciiBlank()) {
            throwRuntimeException("Instance protocol cannot be null or empty")
            return None;
        }

        let syslogProtocol = protocol.toAsciiLower()

        let syslogServer: SyslogServerIF

        synchronized(mtx) {
            if (instances.contains(syslogProtocol)) {
                throwRuntimeException("SyslogServer instance \"" + syslogProtocol + "\" already defined.")
                return None
            }

            try {
                // var syslogClass: ClassTypeInfo = config.getSyslogServerClass()
                // syslogServer = syslogClass.construct(Array<Any>()) as SyslogServerIF
                // 仓颉中反射创建实例有问题，使用直接创建
                syslogServer = config.createSyslogServer()
            } catch (e: Exception) {
                throw SyslogRuntimeException(e.message)
            }

            syslogServer.initialize(syslogProtocol, config)

            instances.put(syslogProtocol, syslogServer)
        }

        return syslogServer;
    }

    /**
     * 获取一个线程化的 SyslogServerIF 实例。
     * @param protocol 协议对应的协议字符串
     * @param config SyslogServerConfigIF 配置
     * @return 线程化的 SyslogServerIF 实例
     */
    public static func createThreadedInstance(protocol: String, config: SyslogServerConfigIF): SyslogServerIF {
        createInstance(protocol, config)
        var server: SyslogServerIF = getThreadedInstance(protocol);
        return server
    }

    /**
     * 销毁一个指定协议的实例。
     * @param protocol 协议对应的协议字符串
     */
    public static func destroyInstance(protocol: String) {
        if (protocol.isEmpty() || protocol.isAsciiBlank()) {
            return;
        }

        var _protocol: String = protocol.toAsciiLower();

        synchronized(mtx) {
            if (instances.contains(_protocol)) {
                sleep(THREAD_LOOP_INTERVAL_DEFAULT * Duration.millisecond)

                var syslogServer: SyslogServerIF = (instances[_protocol] as SyslogServerIF).getOrThrow()

                try {
                    syslogServer.shutdown();
                } finally {
                    instances.remove(_protocol);
                }
            } else {
                throwRuntimeException(
                    "Cannot destroy server protocol \"" + protocol + "\" instance; call shutdown instead");
                return;
            }
        }
    }

    /**
     * 销毁一个指定的 SyslogServerIF 实例
     * @param syslogServer 需要销毁的 SyslogServerIF 实例
     */
    public static func destroyInstance(syslogServer: ?SyslogServerIF) {
        if (syslogServer.isNone()) {
            return;
        }

        var protocol = syslogServer.getOrThrow().getProtocol().toAsciiLower();

        synchronized(mtx) {
            if (instances.contains(protocol)) {
                sleep(THREAD_LOOP_INTERVAL_DEFAULT * Duration.millisecond)

                try {
                    syslogServer.getOrThrow().shutdown();
                } finally {
                    instances.remove(protocol);
                }
            } else {
                throwRuntimeException(
                    "Cannot destroy server protocol \"" + protocol + "\" instance; call shutdown instead");
            }
        }
    }

    /**
     * 初始化服务器实例。
     */
    public static func initialize() {
        synchronized(mtx) {
            createInstance("UDP", UDPNetSyslogServerConfig())
            createInstance("TCP", TCPNetSyslogServerConfig())
        }
    }

    /**关闭并销毁所有 SyslogServerIF 协议实例，并清理存储这些实例的集合。*/
    public static func shutdown() {
        for ((k, v) in instances) {
            v.shutdown()
        }
        instances.clear()
    }
}
