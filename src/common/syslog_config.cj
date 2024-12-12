package syslog4cj.common

public interface SyslogConfigIF {
    func createNewInstance(): SyslogIF

    func getFacility(): Int64

    func setFacility(facility: Int64): Unit

    func setFacility(facilityName: String): Unit

    func getPort(): Int64

    func setPort(port: Int64): Unit

    func getLocalName(): String

    func setLocalName(localName: String): Unit

    func getHost(): String

    func setHost(host: String): Unit

    func getIdent(): String

    func setIdent(ident: String): Unit

    func isIncludeIdentInMessageModifier(): Bool

    func setIncludeIdentInMessageModifier(throwExceptionOnInitialize: Bool): Unit

    func isThrowExceptionOnInitialize(): Bool

    func setThrowExceptionOnInitialize(throwExceptionOnInitialize: Bool): Unit

    func isThrowExceptionOnWrite(): Bool

    func setThrowExceptionOnWrite(throwExceptionOnWrite: Bool): Unit

    func isSendLocalTimestamp(): Bool

    func setSendLocalTimestamp(sendLocalTimestamp: Bool): Unit

    func isSendLocalName(): Bool

    func setSendLocalName(sendLocalName: Bool): Unit

    func isTruncateMessage(): Bool

    func setTruncateMessage(truncateMessage: Bool): Unit

    func isUseStructuredData(): Bool

    func setUseStructuredData(useStructuredData: Bool): Unit

    func getMaxMessageLength(): Int64

    func setMaxMessageLength(maxMessageLength: Int64): Unit

    func addMessageModifier(messageModifier: SyslogMessageModifierIF): Unit

    func insertMessageModifier(index: Int64, messageModifier: SyslogMessageModifierIF): Unit

    func removeMessageModifier(messageModifier: SyslogMessageModifierIF): Unit

    func removeAllMessageModifiers(): Unit

    func addBackLogHandler(backLogHandler: SyslogBackLogHandlerIF): Unit

    func insertBackLogHandler(index: Int64, backLogHandler: SyslogBackLogHandlerIF): Unit

    func removeBackLogHandler(backLogHandler: SyslogBackLogHandlerIF): Unit

    func removeAllBackLogHandlers(): Unit
}
