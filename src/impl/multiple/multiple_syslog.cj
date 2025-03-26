package syslog4cj.impl.multiple

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogMessageIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogMessageProcessorIF
import syslog4cj.constants.*
import syslog4cj.Syslog
import std.time.DateTime

public class MultipleSyslog <: SyslogIF {
    protected var syslogProtocol = ""
    protected var multipleSyslogConfig: MultipleSyslogConfig = MultipleSyslogConfig()

    public override func initialize(protocol: String, config: SyslogConfigIF) {
        this.syslogProtocol = protocol

        this.multipleSyslogConfig = (config as MultipleSyslogConfig).getOrThrow {
            SyslogRuntimeException("config must be of type MultipleSyslogConfig")
        }
    }

    public override func getConfig() {
        return this.multipleSyslogConfig
    }

    public override func debug(message: String) {
        log(LEVEL_DEBUG, message)
    }

    public override func debug(message: SyslogMessageIF) {
        log(LEVEL_DEBUG, message)
    }

    public override func critical(message: String) {
        log(LEVEL_CRITICAL, message)
    }

    public override func critical(message: SyslogMessageIF) {
        log(LEVEL_CRITICAL, message)
    }

    public override func error(message: String) {
        log(LEVEL_ERROR, message)
    }

    public override func error(message: SyslogMessageIF) {
        log(LEVEL_ERROR, message)
    }

    public override func alert(message: String) {
        log(LEVEL_ALERT, message)
    }

    public override func alert(message: SyslogMessageIF) {
        log(LEVEL_ALERT, message)
    }

    public override func notice(message: String) {
        log(LEVEL_NOTICE, message)
    }

    public override func notice(message: SyslogMessageIF) {
        log(LEVEL_NOTICE, message)
    }

    public override func emergency(message: String) {
        log(LEVEL_EMERGENCY, message)
    }

    public override func emergency(message: SyslogMessageIF) {
        log(LEVEL_EMERGENCY, message)
    }

    public override func info(message: String) {
        log(LEVEL_INFO, message)
    }

    public override func info(message: SyslogMessageIF) {
        log(LEVEL_INFO, message)
    }

    public override func warn(message: String) {
        log(LEVEL_WARN, message)
    }

    public override func warn(message: SyslogMessageIF) {
        log(LEVEL_WARN, message)
    }

    public override func log(level: Int64, message: String) {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.log(level, message)
        }
    }

    public override func log(level: Int64, message: SyslogMessageIF) {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.log(level, message)
        }
    }

    public override func flush() {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.flush()
        }
    }

    public override func shutdown() {
        for (protocol in this.multipleSyslogConfig.getProtocols()) {
            let syslog = Syslog.getInstance(protocol).getOrThrow()
            syslog.shutdown()
        }
    }

    public override func backLog(_: Int64, _: String, _: Exception) {
        // MultipleSyslog is an aggregator backLog state will be handled by individual Syslog protocols
    }

    public override func backLog(_: Int64, _: String, _: String) {
        // MultipleSyslog is an aggregator backLog state will be handled by individual Syslog protocols
    }

    public override func setMessageProcessor(_: SyslogMessageProcessorIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func getMessageProcessor() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setStructuredMessageProcessor(_: SyslogMessageProcessorIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func getStructuredMessageProcessor() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func getProtocol() {
        return this.syslogProtocol
    }

    public override func log(_: Int64, _: String, _: DateTime) {
    }

    public override func log(_: Int64, _: SyslogMessageIF, _: DateTime) {
    }
}
