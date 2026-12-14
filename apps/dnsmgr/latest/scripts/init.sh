#!/bin/bash
# dnsmgr init hook.
#
# Generated from official installation evidence:
#   - https://github.com/netcccyun/dnsmgr/blob/main/README.md
#     The docker-compose section requires the host directories to exist BEFORE
#     `docker compose up`, and requires mysql/conf/my.cnf with a specific sql_mode.
#     Without my.cnf the mysql container bind-mounts an empty path over
#     /etc/mysql/my.cnf and refuses to start.
#   - https://hub.docker.com/r/netcccyun/dnsmgr
#     Image exposes 80/tcp, WorkingDir /app/www, entrypoint runs supervisord+crond.
#
# Runs with the install directory as cwd, before the containers start.
set -euo pipefail

# 1) Host directories. `./data` is created by 1Panel as an empty placeholder;
#    the mysql subdirectories are not, and compose would fail on a missing bind
#    source.
mkdir -p data mysql/conf mysql/logs mysql/data

# 2) my.cnf -- exact sql_mode from the upstream README. Note that
#    NO_AUTO_CREATE_USER is invalid on MySQL 8 but this image is 5.7.
if [ ! -s mysql/conf/my.cnf ]; then
    cat > mysql/conf/my.cnf <<'CNF'
[mysqld]
sql_mode=STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION
CNF
    echo "init: wrote mysql/conf/my.cnf"
else
    echo "init: mysql/conf/my.cnf already present, kept"
fi

# 3) Make sure the volume roots are writable by the containers.
chmod 755 data mysql mysql/conf mysql/logs mysql/data 2>/dev/null || true
