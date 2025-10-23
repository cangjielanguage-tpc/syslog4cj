package syslog4cj.impl.message.pci

/**
 * PCI 合规日志消息接口
 */
public interface PCISyslogMessageIF {
    /**
     * 获取操作用户标识
     * 
     * @return 执行操作的唯一用户标识
     */
    func getUserId(): String

    /**
     * 获取事件类型
     * 
     * @return 事件分类标识
     */
    func getEventType(): String

    /**
     * 获取事件日期
     * 
     * @return 日期字符串
     */
    func getDate(): String

    /**
     * 获取事件时间
     * 
     * @return 时间字符串
     */
    func getTime(): String

    /**
     * 获取操作状态
     * 
     * @return 事件结果状态
     */
    func getStatus(): String

    /**
     * 获取事件来源
     * 
     * @return 事件发起的系统或位置
     */
    func getOrigination(): String

    /**
     * 获取受影响资源
     * 
     * @return 事件影响的资源标识
     */
    func getAffectedResource(): String
}
