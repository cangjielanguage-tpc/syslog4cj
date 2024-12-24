package syslog4cj.impl.net.tcp

import syslog4cj.impl.net.AbstractNetSyslogConfigIF

public interface TCPNetSyslogConfigIF <: AbstractNetSyslogConfigIF {
    func getDelimiterSequence(): Array<Byte>

    func setDelimiterSequence(delimiterSequence: Array<Byte>): Unit

    func isPersistentConnection(): Bool

    func setPersistentConnection(persistentConnection: Bool): Unit

    func isSoLinger(): Bool

    func setSoLinger(soLinger: Bool): Unit

    func getSoLingerSeconds(): Int64

    func setSoLingerSeconds(soLingerSeconds: Int64): Unit

    func isKeepAlive(): Bool

    func setKeepAlive(keepAlive: Bool): Unit

    func isReuseAddress(): Bool

    func setReuseAddress(reuseAddress: Bool): Unit

    func isSetBufferSize(): Bool

    func setSetBufferSize(setBufferSize: Bool): Unit

    func getFreshConnectionInterval(): Int64

    func setFreshConnectionInterval(interval: Int64): Unit

    func setUseOctetCounting(useFrameHeader: Bool): Unit

    func isUseOctetCounting(): Bool
}
