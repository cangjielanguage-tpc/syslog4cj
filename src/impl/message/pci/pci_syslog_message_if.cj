package syslog4cj.impl.message.pci

public interface PCISyslogMessageIF {
    func getUserId(): String

    func getEventType(): String

    func getDate(): String

    func getTime(): String

    func getStatus(): String

    func getOrigination(): String

    func getAffectedResource(): String
}
