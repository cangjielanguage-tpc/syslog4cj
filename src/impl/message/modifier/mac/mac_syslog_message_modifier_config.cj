package syslog4cj.impl.message.modifier.mac

import crypto.digest.*
import encoding.base64.*
import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifierConfig;

public class MacSyslogMessageModifierConfig <: AbstractSyslogMessageModifierConfig {
    protected var algorithm: ?HashType = None
    protected var key:?Array<UInt8> = None

    public init(algorithm: HashType, keyBytes: Array<UInt8>) {
        this.algorithm = algorithm
        this.key = keyBytes
    }

    public init(algorithm: HashType, base64Key: String) {
        this.algorithm = algorithm
    
        this.key = fromBase64String(base64Key).getOrThrow{
            SyslogRuntimeException("key 解码失败")
            }
    }

    public static func createHmacSHA1(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.SHA1, key)
    }

    public static func createHmacSHA1(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.SHA1, base64Key)
    }

    public static func createHmacSHA256(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.SHA256, key)
    }

    public static func createHmacSHA256(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.SHA256, base64Key)
    }

    public static func createHmacSHA512(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.SHA512, key)
    }

    public static func createHmacSHA512(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.SHA512, base64Key)
    }

    public static func createHmacMD5(key: Array<UInt8>) {
        return MacSyslogMessageModifierConfig(HashType.MD5, key)
    }

    public static func createHmacMD5(base64Key: String) {
        return MacSyslogMessageModifierConfig(HashType.MD5, base64Key);
    }

    public func getAlgorithm() {
        return this.algorithm
    }

    public func getKey() {
        return this.key
    }

    public func setKey(key: Array<UInt8>) {
        this.key = key
    }

}
