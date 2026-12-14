#!/bin/bash
# Creates a database and a user that can access only that database:
#   ./createdb.sh <database name> <user name> <password>
#
# Environment:
#   MYSQL       mysql client command (default: mysql)
#   MYSQL_HOST  host part of the account (default: %, i.e. any host)

set -euo pipefail

if [ $# -ne 3 ]; then
  echo "Usage: $0 dbname dbuser dbpass" >&2
  exit 65
fi

db=$1
user=$2
pass=$3
host=${MYSQL_HOST:-%}

# Names go into SQL as identifiers, so only allow safe characters.
valid='^[A-Za-z0-9_]{1,32}$'
if ! [[ $db =~ $valid ]] || ! [[ $user =~ $valid ]]; then
  echo "$0: database and user names may contain only letters, digits and _ (max 32)" >&2
  exit 65
fi

# Escape the password and host for a single-quoted SQL string.
sql_quote() {
  local s=${1//\\/\\\\} q="'"
  printf '%s' "${s//$q/$q$q}"
}
pass_q=$(sql_quote "$pass")
host_q=$(sql_quote "$host")

# SQL is sent on stdin so the password never appears in the process list.
${MYSQL:-mysql} <<SQL
CREATE DATABASE IF NOT EXISTS \`$db\`;
CREATE USER IF NOT EXISTS '$user'@'$host_q' IDENTIFIED BY '$pass_q';
GRANT ALL ON \`$db\`.* TO '$user'@'$host_q';
SQL
