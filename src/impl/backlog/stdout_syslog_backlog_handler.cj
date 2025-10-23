package syslog4cj.impl.backlog

import syslog4cj.common.SyslogIF

/**
 * 将积压日志输出到标准输出流 (stdout) 的处理器\n
 * 当 Syslog 服务不可用时，将日志消息重定向到系统标准输出。
 */
public class StdOutSyslogBackLogHandler <: AbstractSyslogBackLogHandler {
    /**
     * 创建处理器（默认附加原因信息）
     */
    public init() {
        this(true)
    }
    
    /**
     * 创建处理器
     * 
     * @param appendReason 是否在日志中附加原因信息
     */
    public init(appendReason: Bool) {
        this.appendReason = appendReason
    }
    
    /**
     * 初始化处理器（空实现）
     */
    public override func initialize(): Unit {}

    /**
     * syslog不可用时执行的处理
     *
     * @param syslog 发生down的SyslogIF实例
     * @param reason 错误原因
     */
    public override func down(syslog: SyslogIF, reason: String): Unit {
        println("${syslog.getProtocol()}: DOWN(${reason})")
    }

    /**
     * 不可用的syslog恢复时执行的处理
     *
     * @param syslog 恢复可用的SyslogIF实例
     */
    public override func up(syslog: SyslogIF): Unit {
        println("${syslog.getProtocol()}: UP")
    }

    /**
     * @param syslog  不能正常处理日志的SyslogIF实例
     * @param level   日志级别
     * @param message 日志内容
     * @param reason  不能处理的原因
     */
    public override func log(syslog: SyslogIF, level: Int64, message: String, reason: String): Unit {
        println(combine(syslog, level, message, reason))
    }
}
