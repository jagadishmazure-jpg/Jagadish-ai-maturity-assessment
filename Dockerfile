# Image for the scheduled assessment job (Container Apps job). Offline by default; uploads reports
# to the evidence store only when EVIDENCE_STORAGE_ACCOUNT is set (managed identity, no keys).
# Base image pinned by digest (tag kept for readability); Dependabot's docker ecosystem bumps both.
FROM python:3.15-slim@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 AIMATURITY_HOME=/app
RUN useradd --create-home --uid 10001 assessor
WORKDIR /app
COPY pyproject.toml README.md LICENSE ./
COPY src ./src
COPY framework ./framework
COPY rubric ./rubric
COPY samples ./samples
COPY schemas ./schemas
COPY evals ./evals
COPY a2a ./a2a
# pip is only needed to install the package; it is not shipped in the runtime image.
RUN pip install --no-cache-dir ".[azure]" && python -m pip uninstall -y pip && chown -R assessor /app
USER assessor
ENTRYPOINT ["aimaturity-scheduled"]
CMD ["--out", "/tmp/out"]
