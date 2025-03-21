package syslog4cj.impl.multiple

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogConfigIF
import syslog4cj.common.SyslogBackLogHandlerIF
import syslog4cj.common.SyslogMessageModifierIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.constants.*
import std.collection.ArrayList

public class MultipleSyslogConfig <: SyslogConfigIF {
    protected let syslogProtocols: ArrayList<String>

    public init() {
        this.syslogProtocols = ArrayList()
    }

    public init(protocols: Array<String>) {
        this.syslogProtocols = ArrayList(protocols)
    }

    public override func createNewInstance(): SyslogIF {
        return MultipleSyslog()
    }

    public func getProtocols() {
        return this.syslogProtocols
    }

    public func addProtocol(protocol: String) {
        this.syslogProtocols.append(protocol)
    }

    public func insertProtocol(index: Int64, protocol: String) {
        this.syslogProtocols.insert(index, protocol)
    }

    public func removeProtocol(protocol: String) {
        this.syslogProtocols.removeIf({p => p == protocol})
    }

    public func removeAllProtocols() {
        this.syslogProtocols.clear()
    }

    public override func addBackLogHandler(_: SyslogBackLogHandlerIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func addMessageModifier(_: SyslogMessageModifierIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func getFacility() {
        return SYSLOG_FACILITY_DEFAULT
    }

    public override func getHost() {
        return SYSLOG_HOST_DEFAULT
    }

    public override func getIdent() {
        return ""
    }

    public override func getLocalName() {
        return None<String>
    }

    public override func getPort() {
        return SYSLOG_PORT_DEFAULT
    }

    public override func insertBackLogHandler(_: Int64, _: SyslogBackLogHandlerIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func insertMessageModifier(_: Int64, _: SyslogMessageModifierIF) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func isIncludeIdentInMessageModifier() {
        return INCLUDE_IDENT_IN_MESSAGE_MODIFIER_DEFAULT
    }

    public override func isSendLocalName() {
        return SEND_LOCAL_NAME_DEFAULT
    }

    public override func isSendLocalTimestamp() {
        return SEND_LOCAL_TIMESTAMP_DEFAULT
    }

    public override func isThrowExceptionOnInitialize() {
        return THROW_EXCEPTION_ON_INITIALIZE_DEFAULT
    }

    public override func isThrowExceptionOnWrite() {
        return THROW_EXCEPTION_ON_WRITE_DEFAULT
    }

    public override func removeAllBackLogHandlers() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func removeAllMessageModifiers() {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func removeBackLogHandler(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func removeMessageModifier(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setFacility(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setFacility(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setHost(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setIdent(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setLocalName(_: String) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setIncludeIdentInMessageModifier(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setPort(_: UInt16) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setSendLocalName(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setSendLocalTimestamp(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setThrowExceptionOnInitialize(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func setThrowExceptionOnWrite(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func getMaxMessageLength() {
        return MAX_MESSAGE_LENGTH_DEFAULT
    }

    public override func setMaxMessageLength(_: Int64) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func isTruncateMessage() {
        return TRUNCATE_MESSAGE_DEFAULT
    }

    public override func setTruncateMessage(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }

    public override func isUseStructuredData() {
        return USE_STRUCTURED_DATA_DEFAULT
    }

    public override func setUseStructuredData(_: Bool) {
        throw SyslogRuntimeException("MultipleSyslog is an aggregator; please set the individual protocols")
    }
}
