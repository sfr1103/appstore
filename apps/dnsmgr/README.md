## 产品介绍

**DNSMgr** 是一个基于 PHP 8 + ThinkPHP 的多平台域名解析管理系统。它把阿里云、腾讯云、华为云、Cloudflare、DNSPod 等众多 DNS 服务商的解析记录汇总到同一后台，解决「多个云厂商、多个账号、多个域名，逐个平台登录改解析」的痛点。

镜像内已集成 nginx + php-fpm + crond，由 supervisord 托管；本包另附 MySQL 5.7 数据库容器，装完即可使用，无需自行准备 PHP 环境。

- 上游项目：https://github.com/netcccyun/dnsmgr
- 镜像地址：`netcccyun/dnsmgr:latest`（Docker Hub 仅此一个 tag）
- 运行环境：PHP 8+ / MySQL 5.6+
- 默认端口：8081

## 主要功能

- **多服务商统一管理**：阿里云、腾讯云、华为云、Cloudflare、DNSPod 等，一个后台管理全部解析记录
- **解析批量操作**：批量添加、修改、删除记录，支持按域名筛选
- **Cloudflare 优选 IP**：自动测速并定时切换 CF 优选 IP，适合自建节点场景
- **SSL 证书自动化**：在线申请证书、自动部署到域名，支持续期
- **子账户与开放 API**：可为不同用户分配独立账号并开启 API，便于对接自有系统
- **解析容灾切换**：主记录故障时自动切到备用记录
- **多用户权限**：管理员 / 普通用户分级，域名按用户隔离

## 使用说明

安装完成后访问：

```
http://<服务器IP>:<网页端口>/
```

默认端口 **8081**，首次打开进入安装向导。

### ⚠️ 安装时必须先建数据库

本应用包含 web 与 mysql 两个容器，MySQL **不会自动建库**，安装向导连接数据库前需手动创建：

```bash
docker exec -it dnsmgr-mysql mysql -uroot -p123456 -e "CREATE DATABASE IF NOT EXISTS dnsmgr DEFAULT CHARSET utf8mb4;"
```

安装向导里的数据库填写：

| 字段 | 值 |
| --- | --- |
| 数据库地址 | `dnsmgr-mysql` |
| 端口 | `3306` |
| 用户名 | `root` |
| 密码 | 安装时设置的 MySQL root 密码（默认 `123456`） |
| 数据库名 | `dnsmgr` |

> 如果安装时自定义了实例名，容器名是 `<实例名>-mysql`，把上面的 `dnsmgr-mysql` 替换掉即可。

### 端口说明

| 端口 | 用途 | 本包 |
| --- | --- | --- |
| 80（容器内） | 网页 UI | 映射到宿主机，默认 8081 |
| 3306（容器内） | MySQL | **不映射**，仅容器网络内可达 |

MySQL 不对外暴露是刻意的：web 容器通过服务名 `dnsmgr-mysql:3306` 访问，把 root 端口暴露到公网没有必要。

## 数据与备份

| 宿主机路径 | 容器路径 | 内容 |
| --- | --- | --- |
| `data/` | `/app/www` | 程序文件、上传、配置 |
| `mysql/data/` | `/var/lib/mysql` | 数据库文件 |
| `mysql/conf/my.cnf` | `/etc/mysql/my.cnf` | MySQL 配置（安装时自动生成） |
| `mysql/logs/` | `/logs` | 日志 |

**备份这四个目录即可完整恢复。** `mysql/conf/my.cnf` 由安装脚本按上游要求写入，含特定 `sql_mode`，不要删除。

## 注意事项

- 镜像只有 `latest` 一个 tag，没有版本号可选；升级请用「重建」拉取最新镜像。
- `my.cnf` 中的 `NO_AUTO_CREATE_USER` 是 MySQL 5.7 语法，**不要自行换成 MySQL 8**，否则容器启动失败。
- 主容器用 `supervisord` 管理 nginx / php-fpm / crond，改完 PHP 配置需重启容器。
- 上游提示：若「容灾切换」未自动启动，重启一次 web 容器即可。
