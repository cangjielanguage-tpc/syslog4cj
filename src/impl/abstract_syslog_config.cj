package syslog4cj.impl

import std.collection.ArrayList
import std.sync.ReentrantMutex
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogUtility
import syslog4cj.impl.backlog.StdErrSyslogBackLogHandler
import syslog4cj.constants.*

/**
 * 抽象的Syslog配置类
 */
public abstract class AbstractSyslogConfig <: AbstractSyslogConfigIF {
    protected static let defaultBackLogHandlers = ArrayList<SyslogBackLogHandlerIF>()

    static init() {
        defaultBackLogHandlers.append(StdErrSyslogBackLogHandler())
    }

    protected var facility = SYSLOG_FACILITY_DEFAULT

    protected var ident = ""
    protected var localName: ?String = None

    protected var sendLocalTimestamp = SEND_LOCAL_TIMESTAMP_DEFAULT
    protected var sendLocalName = SEND_LOCAL_NAME_DEFAULT

    protected var includeIdentInMessageModifier = INCLUDE_IDENT_IN_MESSAGE_MODIFIER_DEFAULT
    protected var throwExceptionOnWrite = THROW_EXCEPTION_ON_WRITE_DEFAULT
    protected var throwExceptionOnInitialize = THROW_EXCEPTION_ON_INITIALIZE_DEFAULT

    protected var maxMessageLength = MAX_MESSAGE_LENGTH_DEFAULT
    protected var splitMessageBeginText = SPLIT_MESSAGE_BEGIN_TEXT_DEFAULT.toArray()
    protected var splitMessageEndText = SPLIT_MESSAGE_END_TEXT_DEFAULT.toArray()

    protected var messageModifiers = ArrayList<SyslogMessageModifierIF>()
    protected var backLogHandlers = ArrayList<SyslogBackLogHandlerIF>()

    private let messageModifiersLock = ReentrantMutex()
    private let backLogHandlersLock = ReentrantMutex()

    protected var threaded = THREADED_DEFAULT
    protected var threadLoopInterval = THREAD_LOOP_INTERVAL_DEFAULT * Duration.millisecond

    protected var writeRetries = WRITE_RETRIES_DEFAULT
    protected var maxShutdownWait = MAX_SHUTDOWN_WAIT_DEFAULT

    protected var truncateMessage = TRUNCATE_MESSAGE_DEFAULT
    protected var useStructuredData = USE_STRUCTURED_DATA_DEFAULT

    /**
     * 获取本地名称
     * @return 本地名称
     */
    public override func getLocalName() {
        return localName
    }

    /**
     * 设置本地名称
     * @param localName 本地名称
     */
    public override func setLocalName(localName: String): Unit {
        this.localName = localName
    }

    /**
     * 是否在写入时抛出异常
     * @return 是否在写入时抛出异常
     */
    public override func isThrowExceptionOnWrite() {
        return this.throwExceptionOnWrite
    }

    /**
     * 设置是否在写入时抛出异常
     * @param throwExceptionOnWrite 是否在写入时抛出异常
     */
    public override func setThrowExceptionOnWrite(throwExceptionOnWrite: Bool): Unit {
        this.throwExceptionOnWrite = throwExceptionOnWrite
    }

    /**
     * 是否在初始化时抛出异常
     * @return 是否在初始化时抛出异常
     */
    public override func isThrowExceptionOnInitialize() {
        return this.throwExceptionOnInitialize
    }

    /**
     * 设置是否在初始化时抛出异常
     * @param throwExceptionOnInitialize 是否在初始化时抛出异常
     */
    public override func setThrowExceptionOnInitialize(throwExceptionOnInitialize: Bool) {
        this.throwExceptionOnInitialize = throwExceptionOnInitialize
    }

    /**
     * 获取分割消息的开始文本
     * @return 分割消息的开始文本
     */
    public override func getSplitMessageBeginText() {
        return this.splitMessageBeginText
    }

    /**
     * 设置分割消息的开始文本
     * @param splitMessageBeginText 分割消息的开始文本
     */
    public override func setSplitMessageBeginText(splitMessageBeginText: Array<Byte>) {
        this.splitMessageBeginText = splitMessageBeginText
    }

    /**
     * 设置分割消息的开始文本
     * @param splitMessageBeginText 分割消息的开始文本
     */
    public func setSplitMessageBeginText(splitMessageBeginText: String) {
        this.splitMessageBeginText = splitMessageBeginText.toArray()
    }

    /**
     * 获取分割消息的结束文本
     * @return 分割消息的结束文本
     */
    public override func getSplitMessageEndText() {
        return this.splitMessageEndText
    }

    /**
     * 设置分割消息的结束文本
     * @param splitMessageEndText 分割消息的结束文本
     */
    public override func setSplitMessageEndText(splitMessageEndText: Array<Byte>) {
        this.splitMessageEndText = splitMessageEndText
    }

    /**
     * 设置分割消息的结束文本
     * @param splitMessageEndText 分割消息的结束文本
     */
    public func setSplitMessageEndText(splitMessageEndText: String) {
        this.splitMessageEndText = splitMessageEndText.toArray()
    }

    /**
     * 获取最大消息长度
     * @return 最大消息长度
     */
    public override func getMaxMessageLength() {
        return this.maxMessageLength
    }

    /**
     * 设置最大消息长度
     * @param maxMessageLength 最大消息长度
     */
    public override func setMaxMessageLength(maxMessageLength: Int64) {
        this.maxMessageLength = maxMessageLength
    }

    /**
     * 是否发送本地时间戳
     * @return 是否发送本地时间戳
     */
    public override func isSendLocalTimestamp() {
        return this.sendLocalTimestamp
    }

    /**
     * 设置是否发送本地时间戳
     * @param sendLocalTimestamp 是否发送本地时间戳
     */
    public override func setSendLocalTimestamp(sendLocalTimestamp: Bool) {
        this.sendLocalTimestamp = sendLocalTimestamp
    }

    /**
     * 是否发送本地名称
     * @return 是否发送本地名称
     */
    public override func isSendLocalName() {
        return this.sendLocalName
    }

    /**
     * 设置是否发送本地名称
     * @param sendLocalName 是否发送本地名称
     */
    public override func setSendLocalName(sendLocalName: Bool) {
        this.sendLocalName = sendLocalName
    }

    /**
     * 获取设施
     * @return 设施
     */
    public override func getFacility() {
        return this.facility
    }

    /**
     * 设置设施
     * @param facility 设施
     */
    public override func setFacility(facility: Int64) {
        this.facility = facility
    }

    /**
     * 设置设施
     * @param facilityName 设施名称
     */
    public override func setFacility(facilityName: String) {
        this.facility = SyslogUtility.getFacility(facilityName)
    }

    /**
     * 获取标识
     * @return 标识
     */
    public override func getIdent() {
        return this.ident
    }

    /**
     * 设置标识
     * @param ident 标识
     */
    public override func setIdent(ident: String) {
        this.ident = ident
    }

    /**
     * 添加消息修饰符
     * @param messageModifier 消息修饰符
     */
    public override func addMessageModifier(messageModifier: SyslogMessageModifierIF) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.append(messageModifier)
        }
    }

    /**
     * 插入消息修饰符
     * @param index 索引
     * @param messageModifier 消息修饰符
     */
    public override func insertMessageModifier(index: Int64, messageModifier: SyslogMessageModifierIF) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.insert(index, messageModifier)
        }
    }

    /**
     * 移除消息修饰符
     * @param index 索引
     */
    public override func removeMessageModifier(index: Int64): Unit {
        synchronized(messageModifiersLock) {
            this.messageModifiers.remove(index)
        }
    }

    /**
     * 获取消息修饰符
     * @return 消息修饰符
     */
    public override func getMessageModifiers() {
        return this.messageModifiers
    }

    /**
     * 设置消息修饰符
     * @param messageModifiers 消息修饰符
     */
    public func setMessageModifiers(messageModifiers: ArrayList<SyslogMessageModifierIF>) {
        this.messageModifiers = messageModifiers
    }

    /**
     * 移除所有消息修饰符
     */
    public override func removeAllMessageModifiers() {
        this.messageModifiers.clear()
    }

    /**
     * 添加日志处理器
     * @param backLogHandler 日志处理器
     */
    public override func addBackLogHandler(backLogHandler: SyslogBackLogHandlerIF) {
        synchronized(backLogHandlersLock) {
            backLogHandler.initialize()
            this.backLogHandlers.append(backLogHandler)
        }
    }

    /**
     * 插入日志处理器
     * @param index 索引
     * @param backLogHandler 日志处理器
     */
    public override func insertBackLogHandler(index: Int64, backLogHandler: SyslogBackLogHandlerIF) {
        synchronized(backLogHandlersLock) {
            backLogHandler.initialize()
            this.backLogHandlers.insert(index, backLogHandler)
        }
    }

    /**
     * 移除日志处理器
     * @param index 索引
     */
    public override func removeBackLogHandler(index: Int64): Unit {
        synchronized(backLogHandlersLock) {
            this.backLogHandlers.remove(index)
        }
    }

    /**
     * 获取日志处理器
     * @return 日志处理器
     */
    public override func getBackLogHandlers() {
        if (this.backLogHandlers.isEmpty()) {
            return defaultBackLogHandlers
        }

        return this.backLogHandlers
    }

    /**
     * 设置日志处理器
     * @param backLogHandlers 日志处理器
     */
    public func setBackLogHandlers(backLogHandlers: ArrayList<SyslogBackLogHandlerIF>) {
        this.backLogHandlers = backLogHandlers
    }

    /**
     * 移除所有日志处理器
     */
    public override func removeAllBackLogHandlers() {
        this.backLogHandlers.clear()
    }

    /**
     * 是否在消息修饰符中包含标识
     * @return 是否在消息修饰符中包含标识
     */
    public override func isIncludeIdentInMessageModifier() {
        return this.includeIdentInMessageModifier
    }

    /**
     * 设置是否在消息修饰符中包含标识
     * @param includeIdentInMessageModifier 是否在消息修饰符中包含标识
     */
    public override func setIncludeIdentInMessageModifier(includeIdentInMessageModifier: Bool) {
        this.includeIdentInMessageModifier = includeIdentInMessageModifier
    }

    /**
     * 是否使用线程
     * @return 是否使用线程
     */
    public override func isThreaded() {
        return this.threaded
    }

    /**
     * 设置是否使用线程
     * @param threaded 是否使用线程
     */
    public override func setThreaded(threaded: Bool) {
        this.threaded = threaded
    }

    /**
     * 获取线程循环间隔
     * @return 线程循环间隔
     */
    public override func getThreadLoopInterval() {
        return this.threadLoopInterval
    }

    /**
     * 设置线程循环间隔
     * @param threadLoopInterval 线程循环间隔
     */
    public override func setThreadLoopInterval(threadLoopInterval: Int64) {
        this.threadLoopInterval = threadLoopInterval * Duration.millisecond
    }

    /**
     * 获取最大关闭等待时间
     * @return 最大关闭等待时间
     */
    public override func getMaxShutdownWait() {
        return this.maxShutdownWait
    }

    /**
     * 设置最大关闭等待时间
     * @param maxShutdownWait 最大关闭等待时间
     */
    public override func setMaxShutdownWait(maxShutdownWait: Int64) {
        this.maxShutdownWait = maxShutdownWait
    }

    /**
     * 获取写入重试次数
     * @return 写入重试次数
     */
    public override func getWriteRetries() {
        return this.writeRetries
    }

    /**
     * 设置写入重试次数
     * @param writeRetries 写入重试次数
     */
    public override func setWriteRetries(writeRetries: Int64) {
        this.writeRetries = writeRetries
    }

    /**
     * 是否截断消息
     * @return 是否截断消息
     */
    public override func isTruncateMessage() {
        return this.truncateMessage
    }

    /**
     * 设置是否截断消息
     * @param truncateMessage 是否截断消息
     */
    public override func setTruncateMessage(truncateMessage: Bool) {
        this.truncateMessage = truncateMessage
    }

    /**
     * 是否使用结构化数据
     * @return 是否使用结构化数据
     */
    public override func isUseStructuredData() {
        return this.useStructuredData
    }

    /**
     * 设置是否使用结构化数据
     * @param useStructuredData 是否使用结构化数据
     */
    public override func setUseStructuredData(useStructuredData: Bool) {
        this.useStructuredData = useStructuredData
        setMaxMessageLength(MAX_MESSAGE_LENGTH_RFC5424)
    }

    /**
     * 创建Syslog写入器
     * @return Syslog写入器
     */
    public open func createSyslogWriter(): ?AbstractSyslogWriter {
        return None
    }
}
