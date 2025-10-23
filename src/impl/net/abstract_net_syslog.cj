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
    /**
     * 主机地址缓存同步对象（确保线程安全）
     */
    protected static let cachedHostAddressSyncObject = ReentrantMutex()
    
    /**
     * 缓存的主机地址（可选）
     */
    protected var cachedHostAddress: ?IPAddress = None
    
    /**
     * 网络 Syslog 配置接口
     */
    protected var netSyslogConfig: ?AbstractNetSyslogConfigIF = None

    /**
     * 初始化网络 Syslog 配置
     * 
     * @throws SyslogRuntimeException 配置未实现 AbstractNetSyslogConfigIF 接口时抛出
     */
    protected open func initialize() {
        try {
            // 验证配置类型并转换为网络配置接口
            this.netSyslogConfig = (this.syslogConfig.getOrThrow() as AbstractNetSyslogConfigIF).getOrThrow()
        } catch (e: Exception) {
            throw SyslogRuntimeException("config must implement interface AbstractNetSyslogConfigIF");
        }
    }

    /**
     * 获取目标主机的 IP 地址\n
     * 根据配置决定是否使用缓存的主机地址解析结果，
     * 支持线程安全的地址缓存机制。
     * 
     * @return 解析后的 IP 地址对象
     */
    public func getHostAddress(): IPAddress {
        let hostAddress: IPAddress

        // 检查是否启用主机地址缓存
        if (this.netSyslogConfig.getOrThrow().isCacheHostAddress()) {
            // 缓存未初始化时进行线程安全初始化
            if (this.cachedHostAddress.isNone()) {
                synchronized(cachedHostAddressSyncObject) {
                    if (this.cachedHostAddress.isNone()) {
                        this.cachedHostAddress = SyslogUtility.getInetAddress(this.syslogConfig.getOrThrow().getHost())
                    }
                }
            }

            // 返回缓存的主机地址
            hostAddress = this.cachedHostAddress.getOrThrow()
        } else {
            // 不启用缓存，每次重新解析
            hostAddress = SyslogUtility.getInetAddress(this.syslogConfig.getOrThrow().getHost())
        }

        return hostAddress
    }
}
