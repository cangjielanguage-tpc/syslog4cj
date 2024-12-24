package syslog4cj.impl.net.tcp

import syslog4cj.impl.net.AbstractNetSyslogConfig
import syslog4cj.impl.AbstractSyslogWriter
import syslog4cj.constants.*

public class TCPNetSyslogConfig <: AbstractNetSyslogConfig & TCPNetSyslogConfigIF {
    public override func createNewInstance() {
        return TCPNetSyslog()
    }

    public static let SYSTEM_DELIMITER_SEQUENCE: Array<Byte> = TCP_DELIMITER_SEQUENCE_DEFAULT.toArray()

    protected var delimiterSequence = SYSTEM_DELIMITER_SEQUENCE

    protected var persistentConnection = TCP_PERSISTENT_CONNECTION_DEFAULT

    protected var soLinger = TCP_SO_LINGER_DEFAULT
    protected var soLingerSeconds = TCP_SO_LINGER_SECONDS_DEFAULT

    protected var keepAlive = TCP_KEEP_ALIVE_DEFAULT

    protected var reuseAddress = TCP_REUSE_ADDRESS_DEFAULT

    protected var setBufferSize = TCP_SET_BUFFER_SIZE_DEFAULT

    protected var freshConnectionInterval = TCP_FRESH_CONNECTION_INTERVAL_DEFAULT

    private var useOctetCounting: Bool = false

    protected func initialize() {
        //
    }

    public init() {
        initialize()
    }

    public init(facility: Int64, host: String, port: UInt16) {
        super(facility, host, port)
        initialize()
    }

    public init(facility: Int64, host: String) {
        super(facility, host)
        initialize()
    }

    public init(facility: Int64) {
        super(facility)
        initialize()
    }

    public init(host: String, port: UInt16) {
        super(host, port)
        initialize()
    }

    public init(host: String) {
        super(host)
        initialize()
    }

    public func getDelimiterSequence() {
        return this.delimiterSequence
    }

    public func setDelimiterSequence(delimiterSequence: Array<Byte>) {
        this.delimiterSequence = delimiterSequence
    }

    public func setDelimiterSequence(delimiterSequence: String) {
        this.delimiterSequence = delimiterSequence.toArray()
    }

    public func isPersistentConnection() {
        return this.persistentConnection
    }

    public func setPersistentConnection(persistentConnection: Bool) {
        this.persistentConnection = persistentConnection
    }

    public func isSoLinger() {
        return this.soLinger
    }

    public func setSoLinger(soLinger: Bool) {
        this.soLinger = soLinger
    }

    public func getSoLingerSeconds() {
        return this.soLingerSeconds
    }

    public func setSoLingerSeconds(soLingerSeconds: Int64) {
        this.soLingerSeconds = soLingerSeconds
    }

    public func isKeepAlive() {
        return this.keepAlive
    }

    public func setKeepAlive(keepAlive: Bool) {
        this.keepAlive = keepAlive
    }

    public func isReuseAddress() {
        return this.reuseAddress
    }

    public func setReuseAddress(reuseAddress: Bool) {
        this.reuseAddress = reuseAddress
    }

    public func isSetBufferSize() {
        return this.setBufferSize
    }

    public func setSetBufferSize(setBufferSize: Bool) {
        this.setBufferSize = setBufferSize
    }

    public func getFreshConnectionInterval() {
        return freshConnectionInterval
    }

    public func setFreshConnectionInterval(freshConnectionInterval: Int64) {
        this.freshConnectionInterval = freshConnectionInterval
    }

    public func setUseOctetCounting(useOctetCounting: Bool) {
        this.useOctetCounting = useOctetCounting
    }

    public func isUseOctetCounting() {
        return this.useOctetCounting
    }

    public override func createSyslogWriter() {
        return TCPNetSyslogWriter() as AbstractSyslogWriter
    }
}
