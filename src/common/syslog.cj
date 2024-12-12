package syslog4cj.common

public interface SyslogIF {
    func initialize(protocol: String, config: SyslogConfigIF): Unit
    func shutdown(): Unit
    func getProtocol(): String
}
