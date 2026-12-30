FROM python:3.15-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a AS build
ENV POETRY_VERSION=1.8.4 PIP_NO_CACHE_DIR=1
RUN pip install "poetry==$POETRY_VERSION"
WORKDIR /app
COPY pyproject.toml poetry.lock* ./
RUN poetry config virtualenvs.in-project true && poetry install --only main --no-root
COPY nextcloud_todos ./nextcloud_todos
COPY alembic ./alembic
COPY alembic.ini ./alembic.ini
COPY openclaw-plugin ./openclaw-plugin
RUN poetry install --only main

FROM python:3.15-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a
RUN useradd -u 10001 -m app
WORKDIR /app
COPY --from=build /app /app
ENV PATH="/app/.venv/bin:$PATH"
# The release that error reports and log lines carry (docs/adr/0001): the
# commit's short sha, passed by the CI build.
ARG APP_VERSION=0.0.0
ENV APP_VERSION=${APP_VERSION}
USER 10001
ENTRYPOINT ["python", "-m", "nextcloud_todos"]
CMD ["serve"]
