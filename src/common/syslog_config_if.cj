package syslog4cj.common

/**
 * 用于表示Syslog配置的通用接口
 */
public interface SyslogConfigIF {

    /**
     * 创建一个新的Syslog实例
     * @return 创建的Syslog实例
     */
    func createNewInstance(): SyslogIF

    /**
     * 获取facility
     * @return facility
     */
    func getFacility(): Int64

    /**
     * 设置facility值
     * @param facility 要设置的值
     */
    func setFacility(facility: Int64): Unit

    /**
     * 通过字符串设置facility
     * @param facility 要设置的facility
     */
    func setFacility(facilityName: String): Unit

    /**
     * 获取端口号
     * @return 端口号
     */
    func getPort(): UInt16

    /**
     * 设置端口号
     * @param port 端口号
     */
    func setPort(port: UInt16): Unit

    /**
     * 获取本地名称
     * @return 本地名称
     */
    func getLocalName(): ?String

    /**
     * 设置本地名称
     * @param localName 本地名称
     */
    func setLocalName(localName: String): Unit

    /**
     * 获取目标host
     * @return 目标host
     */
    func getHost(): String

    /**
     * 设置目标host
     * @param host 目标host
     */
    func setHost(host: String): Unit

    /**
     * 获取标识信息
     * @return 标识信息
     */
    func getIdent(): String
    
    /**
     * 设置标识信息
     * @param ident 标识信息
     */
    func setIdent(ident: String): Unit

    /**
     * 是否在消息修改器中包含标识信息
     * @return 是否包含
     */
    func isIncludeIdentInMessageModifier(): Bool

    /**
     * 设置是否在消息修改器中包含标识信息
     * @param include 是否包含
     */
    func setIncludeIdentInMessageModifier(include: Bool): Unit

    /**
     * 是否在初始化时抛出异常
     * @return 是否抛出异常
     */
    func isThrowExceptionOnInitialize(): Bool

    /**
     * 设置是否在初始化时抛出异常
     * @param throwExceptionOnInitialize 是否抛出异常
     */
    func setThrowExceptionOnInitialize(throwExceptionOnInitialize: Bool): Unit

    /**
     * 是否在写入时抛出异常
     * @return 是否抛出异常
     */
    func isThrowExceptionOnWrite(): Bool

    /**
     * 设置是否在写入时抛出异常
     * @param throwExceptionOnWrite 是否抛出异常
     */
    func setThrowExceptionOnWrite(throwExceptionOnWrite: Bool): Unit

    /**
     * 是否发送本地时间戳
     * @return 是否发送
     */
    func isSendLocalTimestamp(): Bool

    /**
     * 设置是否发送本地时间戳
     * @param sendLocalTimestamp 是否发送
     */
    func setSendLocalTimestamp(sendLocalTimestamp: Bool): Unit

    /**
     * 是否发送本地主机名
     * @return 是否发送
     */
    func isSendLocalName(): Bool

    /**
     * 设置是否发送本地主机名
     * @param sendLocalName 是否发送
     */
    func setSendLocalName(sendLocalName: Bool): Unit

    /**
     * 是否截断消息
     * @return 是否截断
     */
    func isTruncateMessage(): Bool

    /**
     * 设置是否截断消息
     * @param truncateMessage 是否截断
     */
    func setTruncateMessage(truncateMessage: Bool): Unit

    /**
     * 是否使用结构化数据
     * @return 是否使用
     */
    func isUseStructuredData(): Bool

    /**
     * 设置是否使用结构化数据
     * @param useStructuredData 是否使用
     */
    func setUseStructuredData(useStructuredData: Bool): Unit

    /**
     * 获取最大消息长度
     * @return 最大消息长度
     */
    func getMaxMessageLength(): Int64

    /**
     * 设置最大消息长度
     * @param maxMessageLength 最大消息长度
     */
    func setMaxMessageLength(maxMessageLength: Int64): Unit

    /**
     * 添加消息修改器
     * @param messageModifier 消息修改器
     */
    func addMessageModifier(messageModifier: SyslogMessageModifierIF): Unit

    /**
     * 插入消息修改器
     * @param index 插入位置
     * @param messageModifier 消息修改器
     */
    func insertMessageModifier(index: Int64, messageModifier: SyslogMessageModifierIF): Unit

    /**
     * 移除消息修改器
     * @param index 移除位置
     */
    func removeMessageModifier(index: Int64): Unit

    /**
     * 移除所有消息修改器
     */
    func removeAllMessageModifiers(): Unit

    /**
     * 添加日志处理器
     * @param backLogHandler 日志处理器
     */
    func addBackLogHandler(backLogHandler: SyslogBackLogHandlerIF): Unit

    /**
     * 插入日志处理器
     * @param index 插入位置
     * @param backLogHandler 日志处理器
     */
    func insertBackLogHandler(index: Int64, backLogHandler: SyslogBackLogHandlerIF): Unit

    /**
     * 移除日志处理器
     * @param index 移除位置
     */
    func removeBackLogHandler(index: Int64): Unit

    /**
     * 移除所有日志处理器
     */
    func removeAllBackLogHandlers(): Unit
}
