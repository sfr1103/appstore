## Introduction

**DNSMgr** is a multi-provider DNS record management system built on PHP 8 + ThinkPHP. It aggregates DNS records from Aliyun, Tencent Cloud, Huawei Cloud, Cloudflare, DNSPod and many other providers behind a single admin UI, solving the pain of "multiple clouds, multiple accounts, multiple domains — logging into each console just to edit a record".

The image bundles nginx + php-fpm + crond supervised by supervisord; this package adds a MySQL 5.7 container, so it works right after installation with no PHP environment to prepare.

- Upstream: https://github.com/netcccyun/dnsmgr
- Image: `netcccyun/dnsmgr:latest` (the only tag published on Docker Hub)
- Runtime: PHP 8+ / MySQL 5.6+
- Default port: 8081

## Features

- **Unified multi-provider management**: Aliyun, Tencent Cloud, Huawei Cloud, Cloudflare, DNSPod and more in one backend
- **Bulk record operations**: add, edit and delete records in batches, filter by domain
- **Cloudflare optimised IP**: automatic speed testing with scheduled IP switching, useful for self-hosted nodes
- **SSL automation**: request certificates online and deploy them to domains, with renewal
- **Sub-accounts and open API**: assign per-user accounts and enable API access for integration with your own systems
- **Record failover**: automatically switch to a backup record when the primary fails
- **Multi-user permissions**: admin / regular user levels with per-user domain isolation

## Usage

After installation, open:

```
http://<server-ip>:<web-port>/
```

Default port is **8081**. The first visit shows the install wizard.

### Important: create the database first

This app ships a web container plus MySQL. MySQL **does not create the schema automatically** — create it before filling in the install wizard:

```bash
docker exec -it dnsmgr-mysql mysql -uroot -p123456 -e "CREATE DATABASE IF NOT EXISTS dnsmgr DEFAULT CHARSET utf8mb4;"
```

Install wizard values:

| Field | Value |
| --- | --- |
| Database host | `dnsmgr-mysql` |
| Port | `3306` |
| User | `root` |
| Password | the MySQL root password set at install time (default `123456`) |
| Database | `dnsmgr` |

> If you chose a custom instance name, the container is `<instance>-mysql`; substitute accordingly.

### Ports

| Port | Purpose | This package |
| --- | --- | --- |
| 80 (container) | Web UI | Published, default 8081 |
| 3306 (container) | MySQL | **Not published**, container network only |

MySQL is intentionally not exposed: the web container reaches it at `dnsmgr-mysql:3306`, and publishing MySQL root to the host serves no purpose.

## Data and backup

| Host path | Container path | Contents |
| --- | --- | --- |
| `data/` | `/app/www` | Application files, uploads, config |
| `mysql/data/` | `/var/lib/mysql` | Database files |
| `mysql/conf/my.cnf` | `/etc/mysql/my.cnf` | MySQL config (written by the init hook) |
| `mysql/logs/` | `/logs` | Logs |

Back up these four directories for a full restore. `mysql/conf/my.cnf` is written by the install hook with the `sql_mode` the upstream project requires — do not delete it.

## Notes

- Only the `latest` image tag is published, so there is no version picker; use "rebuild" to pull the newest image.
- `NO_AUTO_CREATE_USER` in `my.cnf` is MySQL 5.7 syntax. **Do not swap in MySQL 8** — the container will fail to start.
- The main container supervises nginx / php-fpm / crond via `supervisord`; restart the container after changing PHP settings.
- Upstream note: if the failover feature does not start on its own, restart the web container once.
