package syslog4cj.impl.net.tcp

import syslog4cj.impl.net.AbstractNetSyslogConfigIF

/**
 * TCP 网络 Syslog 配置接口
 */
public interface TCPNetSyslogConfigIF <: AbstractNetSyslogConfigIF {
    /**
     * 获取分隔符序列
     * @return 分隔符序列
     */
    func getDelimiterSequence(): Array<Byte>

    /**
     * 设置分隔符序列
     * @param delimiterSequence 分隔符序列
     */
    func setDelimiterSequence(delimiterSequence: Array<Byte>): Unit

    /**
     * 是否持久连接
     * @return 是否持久连接
     */
    func isPersistentConnection(): Bool

    /**
     * 设置是否持久连接
     * @param persistentConnection 是否持久连接
     */
    func setPersistentConnection(persistentConnection: Bool): Unit

    /**
     * 是否启用 SO_LINGER
     * @return 是否启用 SO_LINGER
     */
    func isSoLinger(): Bool

    /**
     * 设置是否启用 SO_LINGER
     * @param soLinger 是否启用 SO_LINGER
     */
    func setSoLinger(soLinger: Bool): Unit

    /**
     * 获取 SO_LINGER 秒数
     * @return SO_LINGER 秒数
     */
    func getSoLingerSeconds(): Int64

    /**
     * 设置 SO_LINGER 秒数
     * @param soLingerSeconds SO_LINGER 秒数
     */
    func setSoLingerSeconds(soLingerSeconds: Int64): Unit

    /**
     * 是否启用 KeepAlive
     * @return 是否启用 KeepAlive
     */
    func isKeepAlive(): Bool

    /**
     * 设置是否启用 KeepAlive
     * @param keepAlive 是否启用 KeepAlive
     */
    func setKeepAlive(keepAlive: Bool): Unit

    /**
     * 是否重用地址
     * @return 是否重用地址
     */
    func isReuseAddress(): Bool

    /**
     * 设置是否重用地址
     * @param reuseAddress 是否重用地址
     */
    func setReuseAddress(reuseAddress: Bool): Unit

    /**
     * 是否设置缓冲区大小
     * @return 是否设置缓冲区大小
     */
    func isSetBufferSize(): Bool

    /**
     * 设置是否设置缓冲区大小
     * @param setBufferSize 是否设置缓冲区大小
     */
    func setSetBufferSize(setBufferSize: Bool): Unit

    /**
     * 获取新连接间隔
     * @return 新连接间隔
     */
    func getFreshConnectionInterval(): Int64

    /**
     * 设置新连接间隔
     * @param interval 新连接间隔
     */
    func setFreshConnectionInterval(interval: Int64): Unit

    /**
     * 设置是否使用八位计数
     * @param useFrameHeader 是否使用八位计数
     */
    func setUseOctetCounting(useFrameHeader: Bool): Unit

    /**
     * 是否使用八位计数
     * @return 是否使用八位计数
     */
    func isUseOctetCounting(): Bool
}
