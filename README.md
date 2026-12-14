mysql-users
===========

Takes a list of usernames and creates a MySQL database and user for each name, with access only to their own database.

Requires MySQL 5.7+ or MariaDB 10.1+ (uses `CREATE USER IF NOT EXISTS`), and a `mysql` client that can log in as an admin without a password prompt (for example through `~/.my.cnf`).

## Syntax
Create a database and user for everyone on a class list:

`./addclass.pl class_list > passwords.tsv`

`class_list` is a plain-text file with one username per line. Usernames may contain only letters, digits and `_` (max 32 characters). Each user gets their own random password; the script prints `username<TAB>password` for each account so you can hand them out. Keep `passwords.tsv` private and delete it when you are done.

One-off user creation:

`./createdb.sh [database_name] [user_name] [password]`

Permissions:
If a user already had other privileges (for example on other databases), you can strip them back to just their own database:

`./modclass.pl class_list`

This revokes all of each user's privileges and grants access only to their own database. It does not change passwords. For a single user: `./moddb.sh [database_name] [user_name] [optional new password]`.

## Options
Set these environment variables to change the defaults:

- `MYSQL_HOST`: host part of each account. Defaults to `%` (any host); set it to e.g. `localhost` or `10.0.0.%` to limit where students can log in from.
- `MYSQL`: the client command, e.g. `MYSQL="mysql -h dbserver -u admin"`.
