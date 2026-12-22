# CodeTeamMem Cloud Sandbox Templates

Cloud-built `linux/amd64` container images for Alibaba Cloud **Agent Sandbox Flash (华北2·北京)** — built purely via GitHub Actions and published to GHCR (no local Docker required, no Aliyun API keys stored in GitHub).

## Included Environment (`Dockerfile` — `v2`)
- Base: `python:3.12-slim` (`linux/amd64`, compressed layers ~215 MB)
- System tools: `bash`, `git`, `curl`, `ca-certificates`, `procps`, `ripgrep`, `tmux`
- Non-root user: `worker` (`uid=1000`, container default remains `root` for E2B `envd` compatibility)
- Preinstalled Python packages:
  - `uv`
  - `pytest==8.4.2`, `PyYAML==6.0.4`, `pydantic==2.14.4`, `python-dotenv`
  - `openhands-sdk==1.68.0`, `openhands-tools==1.68.0` (`--no-deps`, terminal-only without browser/video bloat)
  - Stage 5 runtime deps: `psutil==7.2.2`, `libtmux==0.70.0`, `binaryornot==0.6.0`, `func-timeout==4.3.5`
  - LLM & HTTP SDKs: `openai==2.54.0`, `litellm==1.108.30`, `tiktoken==0.14.0`, `httpx==0.29.0`, `requests==2.34.2`, `tenacity==9.1.4`
- Offline `tiktoken` cache (`TIKTOKEN_CACHE_DIR=/opt/token-cache`, world-readable by `worker`):
  - Pre-cached `cl100k_base` (`9b5ad71b2ce5302211f9c61530b329a4922fc6a4`, build-verified SHA-256 `223921b76ee99bde995b7ff738513eef100fb51d18c93597a113bcffe865b2a7`) and `o200k_base`
- Default non-secret env vars: `PYTHONDONTWRITEBYTECODE=1`, `PYTHONUNBUFFERED=1`, `OPENHANDS_SUPPRESS_BANNER=1`, `LITELLM_LOCAL_MODEL_COST_MAP=True`, `GRADER_DOCKER=0`, `TIKTOKEN_CACHE_DIR=/opt/token-cache`

## Published Beijing Flash Templates (Verified 2026-12-22)

| Alias | Template ID | Spec | Image / Base | Start Latency | Idle Cost | Status |
|---|---|---|---|---:|---|---|
| `codeteammem-se-openhands-v2` | `86pnvsy0taw4kfbnm21j` | 4 vCPU / 4 GiB / 15 GiB | `ghcr.io/imliuxc/codeteammem-sandbox-templates:v2` (Python 3.12.16 + OpenHands SDK/Tools + Stage 5 deps + offline `cl100k_base`/`o200k_base` + `tmux` + `worker`) | 0.90s cold / 0.36s repeat | ¥0 (Prewarm OFF) | **Default** |
| `codeteammem-se-openhands-v1` | `2obplmdbxssim6nza4w0` | 4 vCPU / 4 GiB / 15 GiB | `ghcr.io/imliuxc/codeteammem-sandbox-templates:v1` (Python 3.12.16 + OpenHands SDK 1.68.0 + pytest 8.4.2) | 1.69s | ¥0 (Prewarm OFF) | Legacy (kept for compatibility) |
| `codeteammem-se-4c4g` | `ms90u18jm6lh1gkrbx73` | 4 vCPU / 4 GiB / 15 GiB | `code-interpreter-v1` (Python 3.13.14 + git + pytest 9.0.3) | 1.76s | ¥0 (Prewarm OFF) | Non-OpenHands CPU/pytest default |

## Workflow
1. Edit `Dockerfile` (and bump the default tag in `.github/workflows/build-image.yml` when cutting a new version) and push to `main`.
2. GitHub Actions builds `linux/amd64` and pushes `ghcr.io/imliuxc/codeteammem-sandbox-templates:v2` (plus `:sha-<12>` and `:latest`).
3. Convert to an Alibaba Cloud Beijing Agent Sandbox Flash template locally (reading `E2B_API_KEY` from local secure credential storage, never committing keys):
   ```python
   from e2b import Template, default_build_logger

   build = Template.build(
       Template().from_image("ghcr.io/imliuxc/codeteammem-sandbox-templates:v2"),
       name="codeteammem-se-openhands-v2",
       cpu_count=4,
       memory_mb=4096,
       on_build_logs=default_build_logger(),
       api_key=api_key,
       api_url="https://api.cn-beijing.sandbox.aliyuncs.com",
       domain="cn-beijing.sandbox.aliyuncs.com",
   )
   ```
