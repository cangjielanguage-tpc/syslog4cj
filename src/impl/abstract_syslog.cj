package syslog4cj.impl

import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogIF
import syslog4cj.impl.message.structured.StructuredSyslogMessageIF
import syslog4cj.impl.message.structured.StructuredSyslogMessage
import syslog4cj.impl.message.processor.SyslogMessageProcessor
import syslog4cj.impl.message.processor.structured.StructuredSyslogMessageProcessor
import syslog4cj.common.SyslogMessageIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.*
import std.sync.ReentrantMutex
import std.collection.ArrayList
import std.time.DateTime

public abstract class AbstractSyslog <: SyslogIF {
    protected var syslogProtocol = ""

    protected var syslogConfig: ?AbstractSyslogConfigIF = None

    protected var syslogMessageProcessor: ?SyslogMessageProcessorIF = None
    protected var structuredSyslogMessageProcessor: ?SyslogMessageProcessorIF = None

    protected let backLogStatusSyncObject = ReentrantMutex()

    protected var backLogStatus = false
    protected var notifiedBackLogHandlers = ArrayList<SyslogBackLogHandlerIF>()

    protected func getBackLogStatus() {
        synchronized(this.backLogStatusSyncObject) {
            return this.backLogStatus
        }
    }

    public func setBackLogStatus(backLogStatus: Bool) {
        if (this.backLogStatus != backLogStatus) {
            synchronized(this.backLogStatusSyncObject) {
                if (!backLogStatus) {
                    for (backLogHandler in this.notifiedBackLogHandlers) {
                        backLogHandler.up(this)
                    }
                    this.notifiedBackLogHandlers.clear()
                }

                this.backLogStatus = backLogStatus
            }
        }
    }

    public override func initialize(protocol: String, config: SyslogConfigIF): Unit {
        this.syslogProtocol = protocol

        this.syslogConfig = (config as AbstractSyslogConfigIF).getOrThrow {
            SyslogRuntimeException("provided config must implement AbstractSyslogConfigIF")
        }

        initialize()
    }

    public func getMessageProcessor(): SyslogMessageProcessorIF {
        if (this.syslogMessageProcessor.isNone()) {
            this.syslogMessageProcessor = SyslogMessageProcessor.getDefault()
        }

        return this.syslogMessageProcessor.getOrThrow()
    }

    public func getStructuredMessageProcessor(): SyslogMessageProcessorIF {
        if (this.structuredSyslogMessageProcessor.isNone()) {
            this.structuredSyslogMessageProcessor = StructuredSyslogMessageProcessor.getDefault()
        }

        return this.structuredSyslogMessageProcessor.getOrThrow()
    }

    public func setMessageProcessor(messageProcessor: SyslogMessageProcessorIF) {
        this.syslogMessageProcessor = messageProcessor
    }

    public func setStructuredMessageProcessor(messageProcessor: SyslogMessageProcessorIF) {
        this.structuredSyslogMessageProcessor = messageProcessor
    }

    public func getProtocol() {
        return this.syslogProtocol
    }

    public override func getConfig() {
        return this.syslogConfig.getOrThrow()
    }

    public func log(level: Int64, message: String) {
        if (this.syslogConfig.getOrThrow().isUseStructuredData()) {
            let structuredMessage = StructuredSyslogMessage("", "", None, message)

            log(getStructuredMessageProcessor(), level, structuredMessage.createMessage())
        } else {
            log(getMessageProcessor(), level, message)
        }
    }

    public func log(level: Int64, message: String, datetime: DateTime) {
        if (this.syslogConfig.getOrThrow().isUseStructuredData()) {
            let structuredMessage = StructuredSyslogMessage("", "", None, message)

            log(getStructuredMessageProcessor(), level, structuredMessage.createMessage(), datetime)
        } else {
            log(getMessageProcessor(), level, message, datetime)
        }
    }

    public func log(level: Int64, message: SyslogMessageIF) {
        if (message is StructuredSyslogMessageIF) {
            if (getMessageProcessor() is StructuredSyslogMessageProcessor) {
                log(getMessageProcessor(), level, message.createMessage())
            } else {
                log(getStructuredMessageProcessor(), level, message.createMessage())
            }
        } else {
            log(getMessageProcessor(), level, message.createMessage())
        }
    }

    public func log(level: Int64, message: SyslogMessageIF, datetime: DateTime) {
        if (message is StructuredSyslogMessageIF) {
            if (getMessageProcessor() is StructuredSyslogMessageProcessor) {
                log(getMessageProcessor(), level, message.createMessage(), datetime)
            } else {
                log(getStructuredMessageProcessor(), level, message.createMessage(), datetime)
            }
        } else {
            log(getMessageProcessor(), level, message.createMessage(), datetime)
        }
    }

    public func debug(message: String) {
        log(LEVEL_DEBUG, message)
    }

    public func notice(message: String) {
        log(LEVEL_NOTICE, message)
    }

    public func info(message: String) {
        log(LEVEL_INFO, message)
    }

    public func warn(message: String) {
        log(LEVEL_WARN, message)
    }

    public func error(message: String) {
        log(LEVEL_ERROR, message)
    }

    public func critical(message: String) {
        log(LEVEL_CRITICAL, message)
    }

    public func alert(message: String) {
        log(LEVEL_ALERT, message)
    }

    public func emergency(message: String) {
        log(LEVEL_EMERGENCY, message)
    }

    public func debug(message: SyslogMessageIF) {
        log(LEVEL_DEBUG, message)
    }

    public func notice(message: SyslogMessageIF) {
        log(LEVEL_NOTICE, message)
    }

    public func info(message: SyslogMessageIF) {
        log(LEVEL_INFO, message)
    }

    public func warn(message: SyslogMessageIF) {
        log(LEVEL_WARN, message)
    }

    public func error(message: SyslogMessageIF) {
        log(LEVEL_ERROR, message)
    }

    public func critical(message: SyslogMessageIF) {
        log(LEVEL_CRITICAL, message)
    }

    public func alert(message: SyslogMessageIF) {
        log(LEVEL_ALERT, message)
    }

    public func emergency(message: SyslogMessageIF) {
        log(LEVEL_EMERGENCY, message)
    }

    protected func prefixMessage(message: String, suffix: String): String {
        let ident = this.syslogConfig.getOrThrow().getIdent()
        if (ident.trimAscii().isEmpty()) {
            return message
        } else {
            return ident + suffix + message
        }
    }

    public open func log(messageProcessor: SyslogMessageProcessorIF, level: Int64, message: String) {
        var _message = ""
        let _config = this.syslogConfig.getOrThrow()

        if (_config.isIncludeIdentInMessageModifier()) {
            _message = prefixMessage(message, IDENT_SUFFIX_DEFAULT)
            _message = modifyMessage(level, _message)
        } else {
            _message = modifyMessage(level, message)
            _message = prefixMessage(_message, IDENT_SUFFIX_DEFAULT)
        }

        try {
            let header = messageProcessor.createSyslogHeader(_config.getFacility(), level, _config.getLocalName(),
                _config.isSendLocalTimestamp(), _config.isSendLocalName())
            write(messageProcessor, level, _message, header)
        } catch (sre: SyslogRuntimeException) {
            backLog(level, _message, sre)

            if (_config.isThrowExceptionOnWrite()) {
                throw sre
            }
        }
    }

    public func log(messageProcessor: SyslogMessageProcessorIF, level: Int64, message: String, datetime: DateTime) {
        var _message = ""
        let _config = this.syslogConfig.getOrThrow()
        if (_config.isIncludeIdentInMessageModifier()) {
            _message = prefixMessage(message, IDENT_SUFFIX_DEFAULT)
            _message = modifyMessage(level, _message)
        } else {
            _message = modifyMessage(level, message)
            _message = prefixMessage(_message, IDENT_SUFFIX_DEFAULT)
        }

        try {
            let header = messageProcessor.createSyslogHeader(_config.getFacility(), level, _config.getLocalName(),
                _config.isSendLocalName(), datetime)
            write(messageProcessor, level, _message, header)
        } catch (sre: SyslogRuntimeException) {
            backLog(level, _message, sre)

            if (_config.isThrowExceptionOnWrite()) {
                throw sre
            }
        }
    }

    protected func write(messageProcessor: SyslogMessageProcessorIF, level: Int64, message: String, header: String): Unit {
        let _config = this.syslogConfig.getOrThrow()
        let h = header.toArray()
        let m = message.toArray()

        var mLength = m.size

        var availableLen = _config.getMaxMessageLength() - h.size

        if (_config.isTruncateMessage()) {
            if (availableLen > 0 && mLength > availableLen) {
                mLength = availableLen
            }
        }

        if (mLength <= availableLen) {
            let data = messageProcessor.createPacketData(h, m, 0, mLength)
            write(level, data)
        } else {
            let splitBeginText = _config.getSplitMessageBeginText()
            let splitEndText = _config.getSplitMessageEndText()

            var pos = 0
            var left = mLength

            while (left > 0) {
                let firstTime = (pos == 0)

                let doSplitBeginText = !splitBeginText.isEmpty() && !firstTime
                let doSplitEndText = !splitBeginText.isEmpty() && (firstTime || (left > (availableLen - splitBeginText.
                    size)))

                var actualAvailableLen = availableLen

                actualAvailableLen -= if (!splitBeginText.isEmpty() && doSplitBeginText) {
                    splitBeginText.size
                } else {
                    0
                }
                actualAvailableLen -= if (!splitEndText.isEmpty() && doSplitEndText) {
                    splitEndText.size
                } else {
                    0
                }

                if (actualAvailableLen > left) {
                    actualAvailableLen = left
                }

                if (actualAvailableLen < 0) {
                    throw SyslogRuntimeException(
                        "Message length < 0; recommendation: increase the size of maxMessageLength")
                }

                let data = messageProcessor.createPacketData(h, m, pos, actualAvailableLen,
                    if (doSplitBeginText) {
                    splitBeginText
                } else {
                    Array<Byte>()
                }, if (doSplitEndText) {
                    splitEndText
                } else {
                    Array<Byte>()
                })

                write(level, data)

                pos += actualAvailableLen
                left -= actualAvailableLen
            }
        }
    }

    protected func initialize(): Unit

    protected func write(level: Int64, message: Array<Byte>): Unit

    protected func modifyMessage(level: Int64, message: String): String {
        let _messageModifiers = this.syslogConfig.getOrThrow().getMessageModifiers()

        if (_messageModifiers.isEmpty()) {
            return message
        }

        var _message = message

        let facility = this.syslogConfig.getOrThrow().getFacility()

        for (messageModifier in _messageModifiers) {
            _message = messageModifier.modify(this, facility, level, _message)
        }

        return _message
    }

    public func backLog(level: Int64, message: String, reasonThrowable: Exception) {
        backLog(level, message, reasonThrowable.toString())
    }

    public func backLog(level: Int64, message: String, reason: String) {
        let status = getBackLogStatus()

        if (!status) {
            setBackLogStatus(true)
        }

        let backLogHandlers = this.syslogConfig.getOrThrow().getBackLogHandlers()

        for (backLogHandler in backLogHandlers) {
            try {
                if (!status) {
                    backLogHandler.down(this, reason)
                    this.notifiedBackLogHandlers.append(backLogHandler)
                }
                backLogHandler.log(this, level, message, reason)
                break
            } catch (_) {
                // Ignore this Exception and go onto next backLogHandler
            }
        }
    }

    public func getWriter(): ?AbstractSyslogWriter
    public func returnWriter(syslogWriter: AbstractSyslogWriter): Unit

    public func createWriterThread(syslogWriter: AbstractSyslogWriter) {
        let future = spawn {
            syslogWriter.run()
        }
        syslogWriter.setThread(future)
        return future
    }

    public func createWriter(): ?AbstractSyslogWriter {
        try {
            let writer = this.syslogConfig.getOrThrow().createSyslogWriter().getOrThrow()
            writer.initialize(this)
            return writer
        } catch (e: Exception) {
            if (this.syslogConfig.getOrThrow().isThrowExceptionOnInitialize()) {
                throw SyslogRuntimeException(e.toString())
            } else {
                return None
            }
        }
    }
}
