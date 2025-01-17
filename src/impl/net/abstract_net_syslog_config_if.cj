package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslogConfigIF

/**
 * 抽象的网络Syslog配置接口
 */
public interface AbstractNetSyslogConfigIF <: AbstractSyslogConfigIF {
    /**
     * 获取是否缓存主机地址
     * @return 是否缓存主机地址
     */
    func isCacheHostAddress(): Bool

    /**
     * 设置是否缓存主机地址
     * @param cacheHostAddress 是否缓存主机地址
     */
    func setCacheHostAddress(cacheHostAddress: Bool): Unit
}
