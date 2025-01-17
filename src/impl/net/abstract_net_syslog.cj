package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslog
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogUtility
import std.sync.ReentrantMutex
import std.net.IPAddress

/**
 * 抽象的网络Syslog实现类
 */
public abstract class AbstractNetSyslog <: AbstractSyslog {
    protected static let cachedHostAddressSyncObject = ReentrantMutex()

    protected var cachedHostAddress: ?IPAddress = None

    protected var netSyslogConfig: ?AbstractNetSyslogConfigIF = None

    /**
     * 初始化网络Syslog配置
     */
    protected open func initialize() {
        try {
            this.netSyslogConfig = (this.syslogConfig.getOrThrow() as AbstractNetSyslogConfigIF).getOrThrow()
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must implement interface AbstractNetSyslogConfigIF");
        }
    }

    /**
     * 获取本地主机的ip地址，使用缓存（如果配置了缓存）
     * @return 本地主机的ip地址
     */
    public func getHostAddress(): IPAddress {
        let hostAddress: IPAddress

        if (this.netSyslogConfig.getOrThrow().isCacheHostAddress()) {
            if (this.cachedHostAddress.isNone()) {
                synchronized(cachedHostAddressSyncObject) {
                    if (this.cachedHostAddress.isNone()) {
                        this.cachedHostAddress = SyslogUtility.getInetAddress(this.syslogConfig.getOrThrow().getHost())
                    }
                }
            }

            hostAddress = this.cachedHostAddress.getOrThrow()
        } else {
            hostAddress = SyslogUtility.getInetAddress(this.syslogConfig.getOrThrow().getHost())
        }

        return hostAddress
    }
}
