# AGENTS.md — docker-cfwarp

> Shared Threat Patrols engineering rules and skills live in `../agents-home/AGENTS.md` and `../agents-home/.agents/` (never create a local `.venv`; `_dev/` is off-limits).

## What this project is

`docker-cfwarp` (`threatpatrols/docker-cfwarp`) packages Cloudflare WARP and GOST into a lightweight Docker image that operates as a NAT gateway and/or SOCKS5/HTTP proxy.

## Layout

- `Dockerfile` — Multi-stage image build installing `cloudflare-warp` and `gost`.
- `entrypoint.sh` — Container supervisor managing `warp-svc`, registration/configuration, `gost`, and egress watchdog.
- `healthcheck/` — Healthcheck scripts (`index.sh`, `connected-to-warp.sh`, `fix-host-connectivity.sh`, `ipcalc`).
- `tests/` — Offline static/regression tests (`tests/test-static.sh`), image build tests (`tests/test-build.sh`), and opt-in live runtime tests (`tests/test-runtime.sh`).
- `docs/` — Zensical documentation site (`docs/zensical.toml`, `docs/pyproject.toml`, `docs/uv.lock`, `docs/docs/`).

## Commands

```bash
make check        # offline static tests + Zensical docs build
make test-static  # ./tests/run.sh static
make test         # ./tests/run.sh (static + Docker build)
make docs-build   # isolated uv Zensical --clean --strict build
```
