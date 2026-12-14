#!/bin/bash
# Removes every privilege a user has, then grants access to their own database only:
#   ./moddb.sh <database name> <user name> [new password]
# The password is changed only if a third argument is given.
#
# Environment:
#   MYSQL       mysql client command (default: mysql)
#   MYSQL_HOST  host part of the account (default: %, i.e. any host)

set -euo pipefail

if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  echo "Usage: $0 dbname dbuser [dbpass]" >&2
  exit 65
fi

db=$1
user=$2
host=${MYSQL_HOST:-%}

valid='^[A-Za-z0-9_]{1,32}$'
if ! [[ $db =~ $valid ]] || ! [[ $user =~ $valid ]]; then
  echo "$0: database and user names may contain only letters, digits and _ (max 32)" >&2
  exit 65
fi

sql_quote() {
  local s=${1//\\/\\\\} q="'"
  printf '%s' "${s//$q/$q$q}"
}
host_q=$(sql_quote "$host")

password_sql=""
if [ $# -eq 3 ]; then
  password_sql="ALTER USER '$user'@'$host_q' IDENTIFIED BY '$(sql_quote "$3")';"
fi

# REVOKE ALL PRIVILEGES, GRANT OPTION removes global *and* per-database
# privileges, unlike REVOKE ALL ON *.*, which only removes global ones.
${MYSQL:-mysql} <<SQL
REVOKE ALL PRIVILEGES, GRANT OPTION FROM '$user'@'$host_q';
GRANT ALL ON \`$db\`.* TO '$user'@'$host_q';
$password_sql
SQL
