package syslog4cj.impl.backlog

import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.LEVEL_WARN

/**
 * 使用备用 Syslog 实例处理积压日志的处理器\n
 * 当主 Syslog 服务不可用时，将日志消息和状态通知转发到配置的备用 Syslog 实例。
 */
public class SyslogBackLogHandler <: AbstractSyslogBackLogHandler {
    /**备用 Syslog 实例*/
    protected let syslog: SyslogIF
    /**
     * 服务不可用通知的日志级别,
     * 默认值LEVEL_WARN
     */
    protected let downLevel = LEVEL_WARN

     /**
     * 服务恢复通知的日志级别,
     * 默认值LEVEL_WARN
     */
    protected let upLevel = LEVEL_WARN

    /**
     * 创建处理器
     * 
     * @param syslog 备用 Syslog 实例
     */
    public init(syslog: SyslogIF) {
        this.syslog = syslog
    }

     /**
     * 创建处理器
     * 
     * @param syslog 备用 Syslog 实例
     * @param appendReason 是否附加原因信息
     */
    public init(syslog: SyslogIF, appendReason: Bool) {
        this.syslog = syslog
        this.appendReason = appendReason
    }

    /**
     * 初始化处理器（空实现）
     */
    public func initialize() {
        //
    }

   /**
     * 处理积压日志消息
     * 
     * @param syslog 当前不可用的主 Syslog 实例
     * @param level 原始日志级别
     * @param message 日志内容
     * @param reason 日志无法发送的原因
     * 
     * @throws SyslogRuntimeException 当备用实例协议与主实例相同时抛出
     */
    public func log(syslog: SyslogIF, level: Int64, message: String, reason: String): Unit {
        if (this.syslog.getProtocol() == syslog.getProtocol()) {
            throw SyslogRuntimeException(
                'Ignoring this log entry since the backLog protocol "${this.syslog.getProtocol()}" is the same as the main protocol'
            )
        }
        let combinedMessage = combine(syslog, level, message, reason)
        this.syslog.log(level, combinedMessage)
    }

    /**
     * 处理主 Syslog 不可用事件
     * 
     * @param syslog 不可用的主 Syslog 实例
     * @param reason 服务不可用的原因
     */
    public func down(syslog: SyslogIF, reason: String): Unit {
        if (this.syslog.getProtocol() != syslog.getProtocol()) {
            this.syslog.log(this.downLevel, "Syslog protocol \"" + syslog.getProtocol() + "\" is down: " + reason)
        }
    }

    /**
     * 处理主 Syslog 恢复事件
     * 
     * @param syslog 恢复可用的主 Syslog 实例
     */
    public func up(syslog: SyslogIF): Unit {
        if (this.syslog.getProtocol() != syslog.getProtocol()) {
            this.syslog.log(this.downLevel, "Syslog protocol \"" + syslog.getProtocol() + "\" is up")
        }
    }
}
