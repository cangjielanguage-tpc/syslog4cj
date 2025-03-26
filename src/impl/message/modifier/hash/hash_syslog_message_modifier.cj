package syslog4cj.impl.message.modifier.hash

import syslog4cj.common.SyslogIF
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifier
import crypto.digest.*
import std.crypto.digest.*
import encoding.base64.*

public class HashSyslogMessageModifier <: AbstractSyslogMessageModifier {
    protected let config: HashSyslogMessageModifierConfig

    public static func createMD5() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createMD5())
    }

    public static func createSHA1() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA1())
    }

    public static func createSHA160() {
        return createSHA1()
    }

    public static func createSHA256() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA256())
    }

    public static func createSHA384() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA384())
    }

    public static func createSHA512() {
        HashSyslogMessageModifier(HashSyslogMessageModifierConfig.createSHA512())
    }

    public HashSyslogMessageModifier(config: HashSyslogMessageModifierConfig) {
        super(config)
        this.config = config
    }

    protected func obtainMessageDigest(): Digest {
        let hash = getConfig().getHashAlgorithm()
        return match {
            case hash == HashType.MD5 => MD5()
            case hash == HashType.SHA1 => SHA1()
            case hash == HashType.SHA256 => SHA256()
            case hash == HashType.SHA384 => SHA384()
            case hash == HashType.SHA512 => SHA512()
            case _ => throw SyslogRuntimeException("Unknow HashType: ${hash}")
        }
    }

    public func getConfig() {
        return this.config
    }

    public func modify(syslog: SyslogIF, facility: Int64, level: Int64, message: String) {
        let messageBytes = message.toArray()
        let digestInstance = obtainMessageDigest()
        let digestBytes = digest(digestInstance, messageBytes)
        let digestString = toBase64String(digestBytes)

        return message + getConfig().getPrefix() + digestString + getConfig().getSuffix()
    }

    public func verify(message: String, base64Hash: String) {
        let hash = fromBase64String(base64Hash).getOrThrow()
        return verify(message, hash)
    }

    public func verify(message: String, hash: Array<Byte>) {
        let messageBytes = message.toArray()
        let digestInstance = obtainMessageDigest()
        let digestBytes = digest(digestInstance, messageBytes)
        return digestBytes == hash
    }
}
