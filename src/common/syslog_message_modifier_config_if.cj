package syslog4cj.common

/**
 * SyslogMessageModifierConfigIF 提供了一个通用的配置接口，适用于所有
 * Syslog4j 消息修改器实现。
 */
public interface SyslogMessageModifierConfigIF {
    func getPrefix(): String

    func setPrefix(prefix: String): Unit

    func getSuffix(): String

    func setSuffix(suffix: String): Unit
}
