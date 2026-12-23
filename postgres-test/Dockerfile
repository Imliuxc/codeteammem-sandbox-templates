FROM node:24-bookworm-slim AS ts
RUN npm install --prefix /opt/ts --ignore-scripts --no-audit --no-fund \
    typescript@5.9.3 @types/node@20.19.43 smol-toml@1.8.0 undici-types@6.21.0

FROM paradedb/paradedb:0.24.0-pg16
USER root
ENTRYPOINT []
CMD ["sleep", "infinity"]
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash ca-certificates curl git procps ripgrep libgomp1 libatomic1 libstdc++6 \
    tar gzip xz-utils && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /bin/bash worker
RUN curl -fSL --retry 3 https://get.helm.sh/helm-v4.3.0-linux-amd64.tar.gz -o /tmp/helm.tar.gz \
    && echo '86584a54def73570558f66f5111cc53dfed56689637ae32c1201205d494f54fb  /tmp/helm.tar.gz' | sha256sum -c - \
    && tar -C /usr/local/bin -xzf /tmp/helm.tar.gz --strip-components=1 linux-amd64/helm \
    && rm /tmp/helm.tar.gz
COPY --from=ts /usr/local/bin/node /usr/local/bin/node
COPY --from=ts /opt/ts /opt/ts
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
ENV UV_PYTHON_INSTALL_DIR=/opt/python UV_LINK_MODE=copy \
    TIKTOKEN_CACHE_DIR=/opt/token-cache PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 \
    PATH=/opt/venv/bin:/opt/ts/node_modules/.bin:/usr/lib/postgresql/16/bin:/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin
COPY requirements.txt /opt/requirements.txt
RUN uv python install --no-cache 3.13 && uv venv --python 3.13 /opt/venv \
    && uv pip install --python /opt/venv/bin/python --no-cache -r /opt/requirements.txt \
    && python -c "import tiktoken; [tiktoken.get_encoding(x) for x in ('cl100k_base','o200k_base')]" \
    && chmod -R a+rX /opt/python /opt/venv /opt/token-cache
RUN node --version && tsc --version && helm version --short && postgres --version \
    && test -f /usr/share/postgresql/16/extension/vector.control \
    && test -f /usr/share/postgresql/16/extension/pg_search.control \
    && runuser -u worker -- /opt/venv/bin/python -c "import pytest, psycopg2, asyncpg, alembic, numpy, fastapi, tiktoken; print(pytest.__version__)"
