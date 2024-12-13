package syslog4cj

/**
 * SyslogPoolConfigIF 是一个接口，用于为 Apache Commons Pool 提供配置支持。
 */
public interface SyslogPoolConfigIF {
    func getMaxActive(): Int32

    func setMaxActive(maxActive: Int32): Unit

    func getMaxIdle(): Int32

    func setMaxIdle(maxIdle: Int32): Unit

    func getMaxWait(): Int32

    func setMaxWait(maxWait: Int64): Unit

    func getMinEvictableIdleTimeMillis(): Int32

    func setMinEvictableIdleTimeMillis(minEvictableIdleTimeMillis: Int64): Unit

    func getMinIdle(): Int32

    func setMinIdle(minIdle: Int32): Unit

    func getNumTestsPerEvictionRun(): Int32

    func setNumTestsPerEvictionRun(numTestsPerEvictionRun: Int32): Unit

    func getSoftMinEvictableIdleTimeMillis(): Int64

    func setSoftMinEvictableIdleTimeMillis(softMinEvictableIdleTimeMillis: Int64): Unit

    func isTestOnBorrow(): Bool

    func setTestOnBorrow(testOnBorrow: Bool): Unit

    func isTestOnReturn(): Bool

    func setTestOnReturn(testOnReturn: Bool): Unit

    func isTestWhileIdle(): Bool

    func setTestWhileIdle(testWhileIdle: Bool): Unit

    func getTimeBetweenEvictionRunsMillis(): Int64

    func setTimeBetweenEvictionRunsMillis(timeBetweenEvictionRunsMillis: Int64): Unit

    func getWhenExhaustedAction(): Int8

    func setWhenExhaustedAction(whenExhaustedAction: Int8): Unit
}
