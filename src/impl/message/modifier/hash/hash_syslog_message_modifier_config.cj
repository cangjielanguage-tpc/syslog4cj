package syslog4cj.impl.message.modifier.hash

import syslog4cj.common.SyslogRuntimeException
import syslog4cj.impl.message.modifier.AbstractSyslogMessageModifierConfig
import crypto.digest.HashType

/**
 * 哈希日志消息修饰器的配置类\n
 * 用于配置HashSyslogMessageModifier使用的哈希算法类型
 */
public class HashSyslogMessageModifierConfig <: AbstractSyslogMessageModifierConfig {
    /**
     * 当前配置的哈希算法类型
     */
    protected var hashAlgorithm: HashType

    /**
     * 创建使用 MD5 算法的默认配置
     */
    public static func createMD5() {
        HashSyslogMessageModifierConfig(HashType.MD5)
    }

    /**
     * 创建使用 SHA-1 算法的默认配置
     */
    public static func createSHA1() {
        HashSyslogMessageModifierConfig(HashType.SHA1)
    }

    /**
     * 创建使用 SHA-1 算法的默认配置（createSHA1的别名）
     */
    public static func createSHA160() {
        createSHA1()
    }

    /**
     * 创建使用 SHA-256 算法的默认配置
     */
    public static func createSHA256() {
        HashSyslogMessageModifierConfig(HashType.SHA256)
    }

    /**
     * 创建使用 SHA-384 算法的默认配置
     */
    public static func createSHA384() {
        HashSyslogMessageModifierConfig(HashType.SHA384)
    }

    /**
     * 创建使用 SHA-512 算法的默认配置
     */
    public static func createSHA512() {
        HashSyslogMessageModifierConfig(HashType.SHA512)
    }

    /**
     * 使用指定哈希算法创建配置
     * 
     * @param hashAlgorithm 要使用的哈希算法类型
     */
    public HashSyslogMessageModifierConfig(hashAlgorithm: HashType) {
        this.hashAlgorithm = hashAlgorithm
    }

    /**
     * 获取当前配置的哈希算法类型
     * 
     * @return 哈希算法类型
     */
    public func getHashAlgorithm() {
        return this.hashAlgorithm
    }

    /**
     * 设置要使用的哈希算法类型
     * 
     * @param hashAlgorithm 新的哈希算法类型
     */
    public func setHashAlgorithm(hashAlgorithm: HashType) {
        this.hashAlgorithm = hashAlgorithm
    }
}