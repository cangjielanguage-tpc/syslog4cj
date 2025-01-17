package syslog4cj.common

/**
 * SyslogMessageIF 提供了所有 Syslog4j 事件实现的通用接口。
 */
public interface SyslogMessageIF {

    /**
     * 创建消息
     * @return 消息内容
     */
    func createMessage(): String
}
