package syslog4cj.impl.net.udp

import syslog4cj.impl.net.AbstractNetSyslogConfig

/**
 * UDPNetSyslogConfig类
 */
public class UDPNetSyslogConfig <: AbstractNetSyslogConfig {
    /**
     * 创建新的实例
     * @return UDPNetSyslog实例
     */
    public override func createNewInstance() {
        return UDPNetSyslog()
    }

    /**
     * 构造函数
     */
    public init() {
        super()
    }

    /**
     * 构造函数
     * @param facility 设施
     * @param host 主机名
     * @param port 端口号
     */
    public init(facility: Int64, host: String, port: UInt16) {
        super(facility, host, port)
    }

    /**
     * 构造函数
     * @param facility 设施
     * @param host 主机名
     */
    public init(facility: Int64, host: String) {
        super(facility, host)
    }

    /**
     * 构造函数
     * @param facility 设施
     */
    public init(facility: Int64) {
        super(facility)
    }

    /**
     * 构造函数
     * @param host 主机名
     * @param port 端口号
     */
    public init(host: String, port: UInt16) {
        super(host, port)
    }

    /**
     * 构造函数
     * @param host 主机名
     */
    public init(host: String) {
        super(host)
    }
}
