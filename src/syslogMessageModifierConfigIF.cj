package syslog4cj

/**
 * SyslogMessageModifierConfigIF 提供了一个通用的配置接口，适用于所有
 * Syslog4j 消息修改器实现。
 */
public interface SyslogMessageModifierConfigIF <: SyslogConstants & SyslogCharSetIF {
    func getPrefix(): String

    func setPrefix(prefix: String): Unit

    func getSuffix(): Unit

    func setSuffix(suffix: String): Unit
}
