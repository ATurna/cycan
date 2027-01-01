FROM postgres:16-bookworm@sha256:13549a9e842d6c688c77087e518976f54fa998fb961eeb642e9f86ff0af27caa

# The upgrade adds Debian security fixes that the pinned base image does not have yet.
# Both packages come from the PostgreSQL project's signed repository, already set up in the image.
RUN apt-get update \
    && apt-get upgrade --yes \
    && apt-get install --yes --no-install-recommends \
        postgresql-16-pgvector=1.0.0-1.pgdg12+1 \
        postgresql-16-postgis-3=3.7.0+dfsg-3.pgdg12+1 \
    && rm -rf /var/lib/apt/lists/*

COPY extensions.sql /docker-entrypoint-initdb.d/

USER postgres
