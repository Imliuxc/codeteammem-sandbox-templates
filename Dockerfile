FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    OPENHANDS_SUPPRESS_BANNER=1 \
    LITELLM_LOCAL_MODEL_COST_MAP=True \
    GRADER_DOCKER=0

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    git \
    procps \
    ripgrep \
    && rm -rf /var/lib/apt/lists/*

RUN git config --system user.name "CodeTeamMem Builder" \
    && git config --system user.email "builder@codeteammem.local" \
    && git config --system init.defaultBranch main

RUN python -m pip install --no-cache-dir uv \
    && uv pip install --system --no-cache \
      pytest==8.4.2 \
      PyYAML==6.0.4 \
      openhands-sdk==1.68.0 \
      openhands-tools==1.68.0 \
      openai==2.54.0 \
      litellm==1.108.30 \
      tiktoken==0.14.0 \
      httpx==0.29.0 \
      requests==2.34.2 \
      tenacity==9.1.4 \
    && python3 -c "import openhands.sdk, openhands.tools.terminal, pytest, yaml, openai, litellm, tiktoken, httpx, requests, tenacity, sys; print('IMAGE_IMPORTS_OK', sys.version.split()[0])"

WORKDIR /tmp/work

CMD ["sleep", "infinity"]
