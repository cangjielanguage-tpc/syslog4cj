package syslog4cj.impl.message.modifier.hash

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifierConfig
import crypto.digest.HashType


public class HashSyslogMessageModifierConfig <: AbstractSyslogMessageModifierConfig {
    protected var hashAlgorithm: HashType

    public static func createMD5() {
        HashSyslogMessageModifierConfig(HashType.MD5)
    }

    public static func createSHA1() {
        HashSyslogMessageModifierConfig(HashType.SHA1)
    }

    public static func createSHA160() {
        createSHA1()
    }

    public static func createSHA256() {
        HashSyslogMessageModifierConfig(HashType.SHA256)
    }

    public static func createSHA384() {
        HashSyslogMessageModifierConfig(HashType.SHA384)
    }

    public static func createSHA512() {
        HashSyslogMessageModifierConfig(HashType.SHA512)
    }

    public HashSyslogMessageModifierConfig(hashAlgorithm: HashType) {
        this.hashAlgorithm = hashAlgorithm
    }

    public func getHashAlgorithm() {
        return this.hashAlgorithm
    }

    public func setHashAlgorithm(hashAlgorithm: HashType) {
        this.hashAlgorithm = hashAlgorithm
    }
}
