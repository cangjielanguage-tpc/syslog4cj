package syslog4cj.impl

import std.collection.ArrayList
import std.sync.ReentrantMutex
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogUtility
import syslog4cj.impl.backlog.StdErrSyslogBackLogHandler
import syslog4cj.constants.*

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

    public override func getLocalName() {
        return localName
    }

    public override func setLocalName(localName: String): Unit {
        this.localName = localName
    }

    public override func isThrowExceptionOnWrite() {
        return this.throwExceptionOnWrite
    }

    public override func setThrowExceptionOnWrite(throwExceptionOnWrite: Bool): Unit {
        this.throwExceptionOnWrite = throwExceptionOnWrite
    }

    public override func isThrowExceptionOnInitialize() {
        return this.throwExceptionOnInitialize
    }

    public override func setThrowExceptionOnInitialize(throwExceptionOnInitialize: Bool) {
        this.throwExceptionOnInitialize = throwExceptionOnInitialize
    }

    public override func getSplitMessageBeginText() {
        return this.splitMessageBeginText
    }

    public override func setSplitMessageBeginText(splitMessageBeginText: Array<Byte>) {
        this.splitMessageBeginText = splitMessageBeginText
    }

    public func setSplitMessageBeginText(splitMessageBeginText: String) {
        this.splitMessageBeginText = splitMessageBeginText.toArray()
    }

    public override func getSplitMessageEndText() {
        return this.splitMessageEndText
    }

    public override func setSplitMessageEndText(splitMessageEndText: Array<Byte>) {
        this.splitMessageEndText = splitMessageEndText
    }

    public func setSplitMessageEndText(splitMessageEndText: String) {
        this.splitMessageEndText = splitMessageEndText.toArray()
    }

    public override func getMaxMessageLength() {
        return this.maxMessageLength
    }

    public override func setMaxMessageLength(maxMessageLength: Int64) {
        this.maxMessageLength = maxMessageLength
    }

    public override func isSendLocalTimestamp() {
        return this.sendLocalTimestamp
    }

    public override func setSendLocalTimestamp(sendLocalTimestamp: Bool) {
        this.sendLocalTimestamp = sendLocalTimestamp
    }

    public override func isSendLocalName() {
        return this.sendLocalName
    }

    public override func setSendLocalName(sendLocalName: Bool) {
        this.sendLocalName = sendLocalName
    }

    public override func getFacility() {
        return this.facility
    }

    public override func setFacility(facility: Int64) {
        this.facility = facility
    }

    public override func setFacility(facilityName: String) {
        this.facility = SyslogUtility.getFacility(facilityName)
    }

    public override func getIdent() {
        return this.ident
    }

    public override func setIdent(ident: String) {
        this.ident = ident
    }

    public override func addMessageModifier(messageModifier: SyslogMessageModifierIF) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.append(messageModifier)
        }
    }

    public override func insertMessageModifier(index: Int64, messageModifier: SyslogMessageModifierIF) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.insert(index, messageModifier)
        }
    }

    public override func removeMessageModifier(index: Int64): Unit {
        synchronized(messageModifiersLock) {
            this.messageModifiers.remove(index)
        }
    }

    public override func getMessageModifiers() {
        return this.messageModifiers
    }

    public func setMessageModifiers(messageModifiers: ArrayList<SyslogMessageModifierIF>) {
        this.messageModifiers = messageModifiers
    }

    public override func removeAllMessageModifiers() {
        this.messageModifiers.clear()
    }

    public override func addBackLogHandler(backLogHandler: SyslogBackLogHandlerIF) {
        synchronized(backLogHandlersLock) {
            backLogHandler.initialize()
            this.backLogHandlers.append(backLogHandler)
        }
    }

    public override func insertBackLogHandler(index: Int64, backLogHandler: SyslogBackLogHandlerIF) {
        synchronized(backLogHandlersLock) {
            backLogHandler.initialize()
            this.backLogHandlers.insert(index, backLogHandler)
        }
    }

    public override func removeBackLogHandler(index: Int64): Unit {
        synchronized(backLogHandlersLock) {
            this.backLogHandlers.remove(index)
        }
    }

    public override func getBackLogHandlers() {
        if (this.backLogHandlers.isEmpty()) {
            return defaultBackLogHandlers
        }

        return this.backLogHandlers
    }

    public func setBackLogHandlers(backLogHandlers: ArrayList<SyslogBackLogHandlerIF>) {
        this.backLogHandlers = backLogHandlers
    }

    public override func removeAllBackLogHandlers() {
        this.backLogHandlers.clear()
    }

    public override func isIncludeIdentInMessageModifier() {
        return this.includeIdentInMessageModifier
    }

    public override func setIncludeIdentInMessageModifier(includeIdentInMessageModifier: Bool) {
        this.includeIdentInMessageModifier = includeIdentInMessageModifier
    }

    public override func isThreaded() {
        return this.threaded
    }

    public override func setThreaded(threaded: Bool) {
        this.threaded = threaded
    }

    public override func getThreadLoopInterval() {
        return this.threadLoopInterval
    }

    public override func setThreadLoopInterval(threadLoopInterval: Int64) {
        this.threadLoopInterval = threadLoopInterval * Duration.millisecond
    }

    public override func getMaxShutdownWait() {
        return this.maxShutdownWait
    }

    public override func setMaxShutdownWait(maxShutdownWait: Int64) {
        this.maxShutdownWait = maxShutdownWait
    }

    public override func getWriteRetries() {
        return this.writeRetries
    }

    public override func setWriteRetries(writeRetries: Int64) {
        this.writeRetries = writeRetries
    }

    public override func isTruncateMessage() {
        return this.truncateMessage
    }

    public override func setTruncateMessage(truncateMessage: Bool) {
        this.truncateMessage = truncateMessage
    }

    public override func isUseStructuredData() {
        return this.useStructuredData
    }

    public override func setUseStructuredData(useStructuredData: Bool) {
        this.useStructuredData = useStructuredData
        setMaxMessageLength(MAX_MESSAGE_LENGTH_RFC5424)
    }

    public open func createSyslogWriter(): ?AbstractSyslogWriter {
        return None
    }
}
