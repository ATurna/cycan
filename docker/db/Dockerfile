FROM postgres:16-bookworm@sha256:8689d381567b857f523c0ec651a5b9143b352dc8b6c96c6823c566ba54a7458a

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
