package syslog4cj.constants
/**
 * 结构化数据空值标记
 */
public const STRUCTURED_DATA_NILVALUE = "-"

/**
 * 空结构化数据元素
 */
public const STRUCTURED_DATA_EMPTY_VALUE = "[0@0]"

/**
 * 默认应用名称
 */
public const STRUCTURED_DATA_APP_NAME_DEFAULT_VALUE = "unknown"

/**
 * 默认进程 ID（使用空值标记）
 */
public const STRUCTURED_DATA_PROCESS_ID_DEFAULT_VALUE = STRUCTURED_DATA_NILVALUE

/**
 * 默认发送的本地名称
 */
public const SEND_LOCAL_NAME_DEFAULT_VALUE = "unknow"

/**
 * 传统 Syslog 时间格式（RFC 3164）
 */
public const SYSLOG_DATEFORMAT = "MMM d HH:mm:ss "

/**
 * 结构化 Syslog 时间格式（RFC 5424）
 */
public const SYSLOG_DATEFORMAT_STRUCTURED = "yyyy-MM-ddTHH:mm:ssOO"

/**
 * 默认主机地址
 */
public const SYSLOG_HOST_DEFAULT = "localhost"

/**
 * 默认端口号
 */
public const SYSLOG_PORT_DEFAULT = 514u16

/**
 * 默认缓冲区大小
 */
public const SYSLOG_BUFFER_SIZE = 1024

/**
 * 默认最大队列大小（-1=无限制）
 */
public const MAX_QUEUE_SIZE_DEFAULT = -1

/**
 * 是否发送本地名称（默认：true）
 */
public const SEND_LOCAL_NAME_DEFAULT = true

/**
 * 是否发送本地时间戳（默认：true）
 */
public const SEND_LOCAL_TIMESTAMP_DEFAULT = true

/**
 * 是否缓存主机地址（默认：true）
 */
public const CACHE_HOST_ADDRESS_DEFAULT = true

/**
 * 是否在修饰器中包含标识符（默认：false）
 */
public const INCLUDE_IDENT_IN_MESSAGE_MODIFIER_DEFAULT = false

/**
 * 初始化失败时是否抛出异常（默认：true）
 */
public const THROW_EXCEPTION_ON_INITIALIZE_DEFAULT = true

/**
 * 写入失败时是否抛出异常（默认：false）
 */
public const THROW_EXCEPTION_ON_WRITE_DEFAULT = false

/**
 * 是否使用结构化数据（默认：false）
 */
public const USE_STRUCTURED_DATA_DEFAULT = false

/**
 * 分割消息前缀文本
 */
public const SPLIT_MESSAGE_BEGIN_TEXT_DEFAULT = "..."

/**
 * 分割消息后缀文本
 */
public const SPLIT_MESSAGE_END_TEXT_DEFAULT = "..."

/**
 * 消息截断默认行为（默认：false）
 */
public const TRUNCATE_MESSAGE_DEFAULT = false

/**
 * TCP 消息分隔符（默认：换行符）
 */
public const TCP_DELIMITER_SEQUENCE_DEFAULT = "\n"

/**
 * 是否保持持久连接（默认：true）
 */
public const TCP_PERSISTENT_CONNECTION_DEFAULT = true

/**
 * 是否启用 SO_LINGER（默认：true）
 */
public const TCP_SO_LINGER_DEFAULT = true

/**
 * SO_LINGER 超时（秒）
 */
public const TCP_SO_LINGER_SECONDS_DEFAULT = 1

/**
 * 是否启用 TCP Keep-Alive（默认：true）
 */
public const TCP_KEEP_ALIVE_DEFAULT = true

/**
 * 是否重用地址（默认：true）
 */
public const TCP_REUSE_ADDRESS_DEFAULT = true

/**
 * 是否设置缓冲区大小（默认：true）
 */
public const TCP_SET_BUFFER_SIZE_DEFAULT = true

/**
 * 新建连接间隔（毫秒，-1=禁用）
 */
public const TCP_FRESH_CONNECTION_INTERVAL_DEFAULT = -1

/**
 * 默认最大消息长度（RFC 3164）
 */
public const MAX_MESSAGE_LENGTH_DEFAULT = 1024

/**
 * RFC 5424 最大消息长度
 */
public const MAX_MESSAGE_LENGTH_RFC5424 = 2048

/**
 * 是否使用线程模式（默认：true）
 */
public const THREADED_DEFAULT = true

/**
 * 线程循环间隔（毫秒）
 */
public const THREAD_LOOP_INTERVAL_DEFAULT = 500

/**
 * 默认写入重试次数
 */
public const WRITE_RETRIES_DEFAULT = 2

/**
 * 最大关闭等待时间（毫秒）
 */
public const MAX_SHUTDOWN_WAIT_DEFAULT = 30000

/**
 * 关闭检查间隔（毫秒）
 */
public const SHUTDOWN_INTERVAL = 100

/**
 * 标识符后缀（默认：": "）
 */
public const IDENT_SUFFIX_DEFAULT = ": "

/**
 * 默认设施类型（用户级别）
 */
public const SYSLOG_FACILITY_DEFAULT = FACILITY_USER