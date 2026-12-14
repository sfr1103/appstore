## Introduction

**FastNet** is a network diagnostics and speed test tool that ships a web UI plus an API, so common network health checks and tests run right in the browser with nothing to install on the client.

## Features

- **Quick Check**: one button starts every test at once and streams latency, up/down throughput, NAT type and IPv6 state for both the device and the browser in real time
- **NAT Type Detection**: RFC5780-based classification from NAT0 to NAT3, with port-mapping and filtering behaviour
- **IPv6 Check**: staged checks of address acquisition, DNS resolution, dual-stack reachability, MTU, ASN and authoritative resolution, with a readiness score
- **Download Speed Test and SpeedTest**: concurrent multi-source download testing plus Ookla SpeedTest compatible runs (latency, up/down, packet loss)
- **LAN Speed Test**: measures browser-to-device LAN throughput, or an upstream test against another FastNet instance

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

- **The container always listens on `0.0.0.0:3200`**; only the host port is configurable (your existing 3200 works as is).
- Health check: `GET /api/health` (the image runs a built-in HEALTHCHECK against it).

### Optional access token

By default there is no token, so anyone who can reach the port can use it. To restrict access, fill in the "Access Token" field; then use either:

- Header: `Authorization: Bearer <token>`
- Query: `http://<server-ip>:<port>/?token=<token>`

### No data directory

FastNet is **stateless**: no volume is needed and nothing is lost when the container is re-created (all configuration lives in environment variables).

### Ports

| Port | Purpose |
|---|---|
| 3200 (container) | Web UI + API, mapped by this package |

## Notes

- **Speed tests generate real traffic**: download tests and SpeedTest actually upload/download against third-party servers, so watch your bandwidth.
- **Do not expose it publicly without a token**: otherwise anyone can use your machine to run speed tests, burn bandwidth, or use it as a probe. Keep it on the LAN, or set a token behind a reverse proxy with source restrictions.
- NAT and IPv6 checks rely on external STUN/speed-test servers, so results depend on your network; a single failed sub-test is normal and does not mean the service is broken.

## License

The image is built and distributed by linkease, with binaries downloaded from the official koolcenter source. Follow the upstream project's terms of use.
