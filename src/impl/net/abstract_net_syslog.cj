package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslog
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogUtility
import std.sync.ReentrantMutex
import std.net.IPAddress

public abstract class AbstractNetSyslog <: AbstractSyslog {
    protected static let cachedHostAddressSyncObject = ReentrantMutex()

    protected var cachedHostAddress: ?IPAddress = None

    protected var netSyslogConfig: ?AbstractNetSyslogConfigIF = None

    protected open func initialize() {
        try {
            this.netSyslogConfig = (this.syslogConfig.getOrThrow() as AbstractNetSyslogConfigIF).getOrThrow()
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must implement interface AbstractNetSyslogConfigIF");
        }
    }

    /**
     * @return Returns an object of InetAddress of the local host, using caching if so directed.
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
