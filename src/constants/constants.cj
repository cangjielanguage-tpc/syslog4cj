package syslog4cj.constants

public const TCP = "tcp"
public const UDP = "udp"
public const UNIX_SYSLOG = "unix_syslog"
public const UNIX_SOCKET = "unix_socket"

public const SEND_LOCAL_NAME_DEFAULT = true
public const SEND_LOCAL_TIMESTAMP_DEFAULT = true
public const CACHE_HOST_ADDRESS_DEFAULT = true

public const INCLUDE_IDENT_IN_MESSAGE_MODIFIER_DEFAULT = false
public const THROW_EXCEPTION_ON_INITIALIZE_DEFAULT = true
public const THROW_EXCEPTION_ON_WRITE_DEFAULT = false
public const USE_STRUCTURED_DATA_DEFAULT = false


public const SPLIT_MESSAGE_BEGIN_TEXT_DEFAULT = "..."
public const SPLIT_MESSAGE_END_TEXT_DEFAULT = "..."
public const  TRUNCATE_MESSAGE_DEFAULT = false

public const MAX_MESSAGE_LENGTH_DEFAULT = 1024
public const MAX_MESSAGE_LENGTH_RFC5424 = 2048

public const THREADED_DEFAULT = true
public const THREAD_LOOP_INTERVAL_DEFAULT= 500


public const WRITE_RETRIES_DEFAULT = 2
public const MAX_SHUTDOWN_WAIT_DEFAULT = 30000

public const FACILITY_KERN = 0
public const FACILITY_USER = 1 << 3
public const FACILITY_MAIL = 2 << 3
public const FACILITY_DAEMON = 3 << 3
public const FACILITY_AUTH = 4 << 3
public const FACILITY_SYSLOG = 5 << 3
public const FACILITY_LPR = 6 << 3
public const FACILITY_NEWS = 7 << 3
public const FACILITY_UUCP = 8 << 3
public const FACILITY_CRON = 9 << 3
public const FACILITY_AUTHPRIV = 10 << 3
public const FACILITY_FTP = 11 << 3

public const FACILITY_NTP = 12 << 3
public const FACILITY_AUDIT = 13 << 3
public const FACILITY_ALERT = 14 << 3
public const FACILITY_CLOCK2 = 15 << 3
public const FACILITY_LOCAL0 = 16 << 3
public const FACILITY_LOCAL1 = 17 << 3
public const FACILITY_LOCAL2 = 18 << 3
public const FACILITY_LOCAL3 = 19 << 3
public const FACILITY_LOCAL4 = 20 << 3
public const FACILITY_LOCAL5 = 21 << 3
public const FACILITY_LOCAL6 = 22 << 3
public const FACILITY_LOCAL7 = 23 << 3


public const LEVEL_DEBUG = 7
public const LEVEL_INFO = 6
public const LEVEL_NOTICE = 5
public const LEVEL_WARN = 4
public const LEVEL_ERROR = 3
public const LEVEL_CRITICAL = 2
public const LEVEL_ALERT = 1
public const LEVEL_EMERGENCY = 0


public const IDENT_SUFFIX_DEFAULT = ": "


public const SYSLOG_FACILITY_DEFAULT = FACILITY_USER