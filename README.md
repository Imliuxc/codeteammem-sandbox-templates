# CodeTeamMem Cloud Sandbox Templates

Cloud-built `linux/amd64` container images for Alibaba Cloud **Agent Sandbox Flash (华北2·北京)** — built purely via GitHub Actions and published to GHCR (no local Docker required, no Aliyun API keys stored in GitHub).

## Included Environment (`Dockerfile`)
- Base: `python:3.12-slim` (`linux/amd64`)
- System tools: `bash`, `git`, `curl`, `ca-certificates`, `procps`, `ripgrep`
- Preinstalled Python packages:
  - `uv`
  - `pytest==8.4.2`, `PyYAML==6.0.4`
  - `openhands-sdk==1.68.0`, `openhands-tools==1.68.0`
  - `openai==2.54.0`, `litellm==1.108.30`, `tiktoken==0.14.0`, `httpx==0.29.0`, `requests==2.34.2`, `tenacity==9.1.4`
- Default non-secret env vars: `PYTHONDONTWRITEBYTECODE=1`, `OPENHANDS_SUPPRESS_BANNER=1`, `LITELLM_LOCAL_MODEL_COST_MAP=True`, `GRADER_DOCKER=0`

## Workflow
1. Edit `Dockerfile` and push to `main` (or run `workflow_dispatch`).
2. GitHub Actions builds `linux/amd64` and pushes `ghcr.io/imliuxc/codeteammem-sandbox-templates:v1` (plus `:sha-<12>` and `:latest`).
3. Convert to an Alibaba Cloud Beijing Agent Sandbox Flash template locally (reading `E2B_API_KEY` from local secure credential storage, never committing keys):
   ```python
   from e2b import Template, default_build_logger

   build = Template.build(
       Template().from_image("ghcr.io/imliuxc/codeteammem-sandbox-templates:v1"),
       name="codeteammem-se-openhands-v1",
       cpu_count=4,
       memory_mb=4096,
       on_build_logs=default_build_logger(),
       api_key=api_key,
       api_url="https://api.cn-beijing.sandbox.aliyuncs.com",
       domain="cn-beijing.sandbox.aliyuncs.com",
   )
   ```
