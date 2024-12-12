package syslog4cj.common

/**
 * SyslogBackLogHandlerIF 提供最后的机会记录那些在Syslog中失败的信息
 */
public interface SyslogBackLogHandlerIF {
    /**
     * 初始化BackLogHandler
     */
    func initialize(): Unit

    /**
     * syslog不可用时执行的处理
     *
     * @param syslog 发生down的SyslogIF实例
     * @param reason 错误原因
     */
    func down(syslog: SyslogIF, reason: String): Unit

    /**
     * 不可用的syslog恢复时执行的处理
     *
     * @param syslog 恢复可用的SyslogIF实例
     */
    func up(syslog: SyslogIF): Unit

    /**
     * @param syslog  不能正常处理日志的SyslogIF实例
     * @param level   日志级别
     * @param message 日志内容
     * @param reason  不能处理的原因
     */
    func log(syslog: SyslogIF, level: Int64, message: String, reason: String): Unit
}
