package syslog4cj.impl

import std.collection.ArrayList
import std.sync.ReentrantMutex
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.SyslogRuntimeException
import syslog4cj.SyslogUtility
import syslog4cj.impl.backlog.printstream.SystemErrSyslogBackLogHandler
import syslog4cj.constants.*

public abstract class AbstractSyslogConfig <: AbstractSyslogConfigIF {
    protected static let defaultBackLogHandlers = ArrayList<SyslogBackLogHandlerIF>()

    static init() {
        defaultBackLogHandlers.append(SystemErrSyslogBackLogHandler())
    }

    protected var facility = SYSLOG_FACILITY_DEFAULT

    protected var ident = ""
    protected var localName = ""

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

    public func getLocalName() {
        return localName
    }

    public func setLocalName(localName: String): Unit {
        this.localName = localName
    }

    public func isThrowExceptionOnWrite() {
        return this.throwExceptionOnWrite
    }

    public func setThrowExceptionOnWrite(throwExceptionOnWrite: Bool): Unit {
        this.throwExceptionOnWrite = throwExceptionOnWrite
    }

    public func isThrowExceptionOnInitialize() {
        return this.throwExceptionOnInitialize
    }

    public func setThrowExceptionOnInitialize(throwExceptionOnInitialize: Bool) {
        this.throwExceptionOnInitialize = throwExceptionOnInitialize
    }

    public func getSplitMessageBeginText() {
        return this.splitMessageBeginText
    }

    public func setSplitMessageBeginText(splitMessageBeginText: Array<Byte>) {
        this.splitMessageBeginText = splitMessageBeginText
    }

    public func setSplitMessageBeginText(splitMessageBeginText: String) {
        this.splitMessageBeginText = splitMessageBeginText.toArray()
    }

    public func getSplitMessageEndText() {
        return this.splitMessageEndText
    }

    public func setSplitMessageEndText(splitMessageEndText: Array<Byte>) {
        this.splitMessageEndText = splitMessageEndText
    }

    public func setSplitMessageEndText(splitMessageEndText: String) {
        this.splitMessageEndText = splitMessageEndText.toArray()
    }

    public func getMaxMessageLength() {
        return this.maxMessageLength
    }

    public func setMaxMessageLength(maxMessageLength: Int64) {
        this.maxMessageLength = maxMessageLength
    }

    public func isSendLocalTimestamp() {
        return this.sendLocalTimestamp
    }

    public func setSendLocalTimestamp(sendLocalTimestamp: Bool) {
        this.sendLocalTimestamp = sendLocalTimestamp
    }

    public func isSendLocalName() {
        return this.sendLocalName
    }

    public func setSendLocalName(sendLocalName: Bool) {
        this.sendLocalName = sendLocalName
    }

    public func getFacility() {
        return this.facility
    }

    public func setFacility(facility: Int64) {
        this.facility = facility
    }

    public func setFacility(facilityName: String) {
        this.facility = SyslogUtility.getFacility(facilityName)
    }

    public func getIdent() {
        return this.ident
    }

    public func setIdent(ident: String) {
        this.ident = ident
    }

    public func addMessageModifier(messageModifier: SyslogMessageModifierIF) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.append(messageModifier)
        }
    }

    public func insertMessageModifier(index: Int64, messageModifier: SyslogMessageModifierIF) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.insert(index, messageModifier)
        }
    }

    public func removeMessageModifier(index: Int64) {
        synchronized(messageModifiersLock) {
            this.messageModifiers.remove(index)
        }
    }

    public func getMessageModifiers() {
        return this.messageModifiers
    }

    public func setMessageModifiers(messageModifiers: ArrayList<SyslogMessageModifierIF>) {
        this.messageModifiers = messageModifiers
    }

    public func removeAllMessageModifiers() {
        this.messageModifiers.clear()
    }

    public func addBackLogHandler(backLogHandler: SyslogBackLogHandlerIF) {
        synchronized(backLogHandlersLock) {
            backLogHandler.initialize()
            this.backLogHandlers.append(backLogHandler)
        }
    }

    public func insertBackLogHandler(index: Int64, backLogHandler: SyslogBackLogHandlerIF) {
        synchronized(backLogHandlersLock) {
            backLogHandler.initialize()
            this.backLogHandlers.insert(index, backLogHandler)
        }
    }

    public func removeBackLogHandler(index: Int64) {
        synchronized(backLogHandlersLock) {
            this.backLogHandlers.remove(index)
        }
    }

    public func getBackLogHandlers() {
        if (this.backLogHandlers.isEmpty()) {
            return defaultBackLogHandlers
        }

        return this.backLogHandlers
    }

    public func setBackLogHandlers(backLogHandlers: ArrayList<SyslogBackLogHandlerIF>) {
        this.backLogHandlers = backLogHandlers
    }

    public func removeAllBackLogHandlers() {
        this.backLogHandlers.clear()
    }

    public func isIncludeIdentInMessageModifier() {
        return this.includeIdentInMessageModifier
    }

    public func setIncludeIdentInMessageModifier(includeIdentInMessageModifier: Bool) {
        this.includeIdentInMessageModifier = includeIdentInMessageModifier
    }

    public func isThreaded() {
        return this.threaded
    }

    public func setThreaded(threaded: Bool) {
        this.threaded = threaded
    }

    public func getThreadLoopInterval() {
        return this.threadLoopInterval
    }

    public func setThreadLoopInterval(threadLoopInterval: Int64) {
        this.threadLoopInterval = threadLoopInterval * Duration.millisecond
    }

    public func getMaxShutdownWait() {
        return this.maxShutdownWait
    }

    public func setMaxShutdownWait(maxShutdownWait: Int64) {
        this.maxShutdownWait = maxShutdownWait
    }

    public func getWriteRetries() {
        return this.writeRetries
    }

    public func setWriteRetries(writeRetries: Int64) {
        this.writeRetries = writeRetries
    }

    public func isTruncateMessage() {
        return this.truncateMessage
    }

    public func setTruncateMessage(truncateMessage: Bool) {
        this.truncateMessage = truncateMessage
    }

    public func isUseStructuredData() {
        return this.useStructuredData
    }

    public func setUseStructuredData(useStructuredData: Bool) {
        this.useStructuredData = useStructuredData
        setMaxMessageLength(MAX_MESSAGE_LENGTH_RFC5424)
    }

    public override func createSyslogWriter(): ?AbstractSyslogWriter {
        return None
    }
}
