#!/bin/sh
set -e

DB_USER="${DB_USER:-admin}"
DB_PASSWORD="${DB_PASSWORD:-StrongPass}"
DB_NAME="${DB_NAME:-appdb}"
DATADIR="/var/lib/mysql"
RUNDIR="/run/mysqld"

MYSQLD=$(command -v mariadbd || command -v mysqld)
MYSQL_INSTALL_DB=$(command -v mariadb-install-db || command -v mysql_install_db)
MYSQL_CLI=$(command -v mariadb || command -v mysql)

mkdir -p "$DATADIR" "$RUNDIR"
chown -R mysql:mysql "$DATADIR" "$RUNDIR"

if [ ! -d "$DATADIR/mysql" ]; then
  echo "[init] Initializing MariaDB datadir at $DATADIR"
  $MYSQL_INSTALL_DB --user=mysql --datadir="$DATADIR"
fi

echo "[init] Ensuring database, user and grants exist"
"$MYSQLD" --skip-networking --socket="$RUNDIR/mysqld.sock" \
  --datadir="$DATADIR" --pid-file="$RUNDIR/mysqld.pid" --user=mysql &
PID=$!

i=0
while [ ! -S "$RUNDIR/mysqld.sock" ] && [ $i -lt 200 ]; do
  sleep 0.1; i=$((i+1))
done

$MYSQL_CLI -u root --socket="$RUNDIR/mysqld.sock" <<SQL
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\`;
CREATE USER IF NOT EXISTS '$DB_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER '$DB_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'%';
GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SQL

echo "[init] Shutting down temporary MariaDB server"
kill "$PID"
wait "$PID" || true

echo "[run] Starting MariaDB server"
exec "$MYSQLD" --user=mysql --datadir="$DATADIR" --bind-address=0.0.0.0 --port=3306 --skip-networking=0
