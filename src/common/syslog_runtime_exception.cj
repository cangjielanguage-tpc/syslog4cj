package syslog4cj.common

/**
 * SyslogRuntimeException 是 RuntimeException 的扩展，通常由 Syslog4j 中的大多数类抛出。
 */
public class SyslogRuntimeException <: Exception {

    /**
     * 构造一个默认的 SyslogRuntimeException 实例，默认异常信息为空。
     */
    public init() {}

    /**
     * 根据异常信息构造一个 SyslogRuntimeException 实例。
     * @param message 异常信息
     */
    public init(message: String) {
        super(message)
    }

    /**
     * 获取异常类名
     * @return 异常类名
     */
    public override func getClassName() {
        return "SyslogRuntimeException"
    }
}
