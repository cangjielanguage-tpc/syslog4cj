package syslog4cj.common

/**
 * SyslogMessageModifierConfigIF 提供了一个通用的配置接口，适用于所有
 * Syslog4j 消息修改器实现。
 */
public interface SyslogMessageModifierConfigIF {

    /**
     * 获取前缀
     * @return 前缀
     */
    func getPrefix(): String

    /**
     * 设置前缀
     * @param prefix 前缀
     */
    func setPrefix(prefix: String): Unit

    /**
     * 获取后缀
     * @return 后缀
     */
    func getSuffix(): String

    /**
     * 设置后缀
     * @param suffix 后缀
     */
    func setSuffix(suffix: String): Unit
}
