package syslog4cj.impl.unix

import syslog4cj.impl.AbstractSyslogConfig
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException

@When[os != "Windows"]
/**
 * UnixSyslogConfig类
 */
public class UnixSyslogConfig <: AbstractSyslogConfig {
    var option = 0

    /**
     * 构造函数
     */
    public UnixSyslogConfig() {
        // Unix-based syslog does not need localName sent
        this.setSendLocalName(false);
    }

    /**
     * 创建新的Syslog实例
     * @return SyslogIF实例
     */
    public override func createNewInstance(): SyslogIF {
        return UnixSyslog()
    }

    /**
     * 获取主机
     * @return 空字符串
     */
    public override func getHost() {
        return ""
    }

    /**
     * 获取端口
     * @return 0
     */
    public override func getPort() {
        return 0u16
    }

    /**
     * 设置主机
     * @param host 主机名
     */
    public override func setHost(host: String) {
        throw SyslogRuntimeException("Host not appropriate for class \"UnixSyslogConfig\"");
    }

    /**
     * 设置端口
     * @param port 端口号
     */
    public override func setPort(port: UInt16) {
        throw SyslogRuntimeException("Port not appropriate for class \"UnixSyslogConfig\"");
    }

    /**
     * 获取选项
     * @return 选项值
     */
    public func getOption() {
        return this.option;
    }

    /**
     * 设置选项
     * @param option 选项值
     */
    public func setOption(option: Int64) {
        this.option = option
    }

    /**
     * 获取最大队列大小
     */
    public override func getMaxQueueSize() {
        throw SyslogRuntimeException("UnixSyslog protocol does not uses a queueing mechanism");
    }

    /**
     * 设置最大队列大小
     * @param maxQueueSize 最大队列大小
     */
    public override func setMaxQueueSize(maxQueueSize: Int64) {
        throw SyslogRuntimeException("UnixSyslog protocol does not uses a queueing mechanism");
    }
}
