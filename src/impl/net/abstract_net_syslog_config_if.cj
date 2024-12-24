package syslog4cj.impl.net

import syslog4cj.impl.AbstractSyslogConfigIF

public interface AbstractNetSyslogConfigIF <: AbstractSyslogConfigIF {
    func isCacheHostAddress(): Bool

    func setCacheHostAddress(cacheHostAddress: Bool): Unit
}
