FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    OPENHANDS_SUPPRESS_BANNER=1 \
    LITELLM_LOCAL_MODEL_COST_MAP=True \
    GRADER_DOCKER=0 \
    TIKTOKEN_CACHE_DIR=/opt/token-cache

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    git \
    procps \
    ripgrep \
    tmux \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home worker

RUN git config --system user.name "CodeTeamMem Builder" \
    && git config --system user.email "builder@codeteammem.local" \
    && git config --system init.defaultBranch main

RUN python -m pip install --no-cache-dir uv \
    && uv pip install --system --no-cache \
      pytest==8.4.2 \
      PyYAML==6.0.4 \
      openhands-sdk==1.68.0 \
      psutil==7.2.2 \
      libtmux==0.70.0 \
      pydantic==2.14.4 \
      openai==2.54.0 \
      litellm==1.108.30 \
      tiktoken==0.14.0 \
      httpx==0.29.0 \
      requests==2.34.2 \
      tenacity==9.1.4 \
      binaryornot==0.6.0 \
      func-timeout==4.3.5 \
      python-dotenv \
    && uv pip install --system --no-cache --no-deps openhands-tools==1.68.0

RUN <<'SH'
set -eu
python3 - <<'PY'
import hashlib
import os
from pathlib import Path

import tiktoken

tiktoken.get_encoding("cl100k_base")
tiktoken.get_encoding("o200k_base")
cache = Path(os.environ["TIKTOKEN_CACHE_DIR"])
vocab = cache / "9b5ad71b2ce5302211f9c61530b329a4922fc6a4"
expected = "223921b76ee99bde995b7ff738513eef100fb51d18c93597a113bcffe865b2a7"
assert vocab.is_file(), f"Missing vocabulary cache: {vocab}"
digest = hashlib.sha256(vocab.read_bytes()).hexdigest()
assert digest == expected, f"Unexpected SHA-256 for {vocab}: {digest}"
print(f"IMAGE_TOKEN_CACHE_OK sha256={digest}")
PY
chmod -R a+rX /opt/token-cache
python3 -c 'import openhands.sdk, openhands.tools.terminal, psutil, libtmux, binaryornot, func_timeout, pydantic, pytest, yaml, openai, litellm, tiktoken, httpx, requests, tenacity, dotenv, sys; print("IMAGE_IMPORTS_OK", sys.version.split()[0])'
SH

WORKDIR /tmp/work

CMD ["sleep", "infinity"]
