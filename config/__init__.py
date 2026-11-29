"""Use PyMySQL as a fallback if mysqlclient is not installed (easier on Windows)."""
try:
    import MySQLdb  # noqa: F401  (mysqlclient)
except ImportError:  # pragma: no cover
    import pymysql

    pymysql.version_info = (2, 2, 1, "final", 0)
    pymysql.install_as_MySQLdb()
