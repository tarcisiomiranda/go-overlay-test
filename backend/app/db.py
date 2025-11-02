import os
import peewee
import pymysql


pymysql.install_as_MySQLdb()


def get_db() -> peewee.MySQLDatabase:
    db_user = os.getenv("DB_USER", "admin")
    db_password = os.getenv("DB_PASSWORD", "StrongPass")
    db_name = os.getenv("DB_NAME", "appdb")
    host = os.getenv("DB_HOST", "127.0.0.1")
    port = int(os.getenv("DB_PORT", "3306"))

    return peewee.MySQLDatabase(
        db_name,
        host=host,
        port=port,
        user=db_user,
        password=db_password,
    )


def get_version() -> str:
    db = get_db()
    db.connect(reuse_if_open=True)
    try:
        cursor = db.execute_sql("SELECT VERSION()")
        version = cursor.fetchone()[0]
        return version
    finally:
        db.close()
