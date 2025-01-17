package syslog4cj.impl.net.tcp

import syslog4cj.impl.net.AbstractNetSyslogConfig
import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.constants.*

/**
 * TCP 网络 Syslog 配置类
 */
public open class TCPNetSyslogConfig <: AbstractNetSyslogConfig & TCPNetSyslogConfigIF {
    /**
     * 创建新的实例
     * @return 新的 TCPNetSyslog 实例
     */
    public override func createNewInstance() {
        return TCPNetSyslog()
    }

    public static let SYSTEM_DELIMITER_SEQUENCE: Array<Byte> = TCP_DELIMITER_SEQUENCE_DEFAULT.toArray()

    protected var delimiterSequence = SYSTEM_DELIMITER_SEQUENCE

    protected var persistentConnection = TCP_PERSISTENT_CONNECTION_DEFAULT

    protected var soLinger = TCP_SO_LINGER_DEFAULT
    protected var soLingerSeconds = TCP_SO_LINGER_SECONDS_DEFAULT

    protected var keepAlive = TCP_KEEP_ALIVE_DEFAULT

    protected var reuseAddress = TCP_REUSE_ADDRESS_DEFAULT

    protected var setBufferSize = TCP_SET_BUFFER_SIZE_DEFAULT

    protected var freshConnectionInterval = TCP_FRESH_CONNECTION_INTERVAL_DEFAULT

    private var useOctetCounting: Bool = false

    /**
     * 构造函数
     */
    public init() {
    }

    /**
     * 构造函数
     * @param facility facility值
     * @param host 主机地址
     * @param port 端口号
     */
    public init(facility: Int64, host: String, port: UInt16) {
        super(facility, host, port)
    }

    /**
     * 构造函数
     * @param facility facility值
     * @param host 主机地址
     */
    public init(facility: Int64, host: String) {
        super(facility, host)
    }

    /**
     * 构造函数
     * @param facility facility值
     */
    public init(facility: Int64) {
        super(facility)
    }

    /**
     * 构造函数
     * @param host 主机地址
     * @param port 端口号
     */
    public init(host: String, port: UInt16) {
        super(host, port)
    }

    /**
     * 构造函数
     * @param host 主机地址
     */
    public init(host: String) {
        super(host)
    }

    /**
     * 获取分隔符序列
     * @return 分隔符序列
     */
    public func getDelimiterSequence() {
        return this.delimiterSequence
    }

    /**
     * 设置分隔符序列
     * @param delimiterSequence 分隔符序列
     */
    public func setDelimiterSequence(delimiterSequence: Array<Byte>) {
        this.delimiterSequence = delimiterSequence
    }

    /**
     * 设置分隔符序列
     * @param delimiterSequence 分隔符序列字符串
     */
    public func setDelimiterSequence(delimiterSequence: String) {
        this.delimiterSequence = delimiterSequence.toArray()
    }

    /**
     * 是否持久连接
     * @return 是否持久连接
     */
    public func isPersistentConnection() {
        return this.persistentConnection
    }

    /**
     * 设置是否持久连接
     * @param persistentConnection 是否持久连接
     */
    public func setPersistentConnection(persistentConnection: Bool) {
        this.persistentConnection = persistentConnection
    }

    /**
     * 是否启用 SO_LINGER
     * @return 是否启用 SO_LINGER
     */
    public func isSoLinger() {
        return this.soLinger
    }

    /**
     * 设置是否启用 SO_LINGER
     * @param soLinger 是否启用 SO_LINGER
     */
    public func setSoLinger(soLinger: Bool) {
        this.soLinger = soLinger
    }

    /**
     * 获取 SO_LINGER 秒数
     * @return SO_LINGER 秒数
     */
    public func getSoLingerSeconds() {
        return this.soLingerSeconds
    }

    /**
     * 设置 SO_LINGER 秒数
     * @param soLingerSeconds SO_LINGER 秒数
     */
    public func setSoLingerSeconds(soLingerSeconds: Int64) {
        this.soLingerSeconds = soLingerSeconds
    }

    /**
     * 是否启用 KeepAlive
     * @return 是否启用 KeepAlive
     */
    public func isKeepAlive() {
        return this.keepAlive
    }

    /**
     * 设置是否启用 KeepAlive
     * @param keepAlive 是否启用 KeepAlive
     */
    public func setKeepAlive(keepAlive: Bool) {
        this.keepAlive = keepAlive
    }

    /**
     * 是否重用地址
     * @return 是否重用地址
     */
    public func isReuseAddress() {
        return this.reuseAddress
    }

    /**
     * 设置是否重用地址
     * @param reuseAddress 是否重用地址
     */
    public func setReuseAddress(reuseAddress: Bool) {
        this.reuseAddress = reuseAddress
    }

    /**
     * 是否设置缓冲区大小
     * @return 是否设置缓冲区大小
     */
    public func isSetBufferSize() {
        return this.setBufferSize
    }

    /**
     * 设置是否设置缓冲区大小
     * @param setBufferSize 是否设置缓冲区大小
     */
    public func setSetBufferSize(setBufferSize: Bool) {
        this.setBufferSize = setBufferSize
    }

    /**
     * 获取新连接间隔
     * @return 新连接间隔
     */
    public func getFreshConnectionInterval() {
        return freshConnectionInterval
    }

    /**
     * 设置新连接间隔
     * @param freshConnectionInterval 新连接间隔
     */
    public func setFreshConnectionInterval(freshConnectionInterval: Int64) {
        this.freshConnectionInterval = freshConnectionInterval
    }

    /**
     * 设置是否使用八位计数
     * @param useOctetCounting 是否使用八位计数
     */
    public func setUseOctetCounting(useOctetCounting: Bool) {
        this.useOctetCounting = useOctetCounting
    }

    /**
     * 是否使用八位计数
     * @return 是否使用八位计数
     */
    public func isUseOctetCounting() {
        return this.useOctetCounting
    }

    /**
     * 创建 Syslog Writer
     * @return Syslog Writer 实例
     */
    public open override func createSyslogWriter() {
        return TCPNetSyslogWriter() as AbstractSyslogWriter
    }
}
