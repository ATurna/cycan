# ADR-0003: One PostgreSQL database, also used as the job queue

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-5, FR-7, NFR-2, NFR-5, NFR-8, SR-7, SR-8

## Context
Cycan stores relational records, 384-dimension vectors and map coordinates, and hands work
between pipeline stages. The target is 5,000 articles a day on a modest machine.

## Options considered
1. PostgreSQL plus a vector store plus Redis or Kafka: each tool is specialised, but there are
   three services to run, secure, back up and fit in memory.
2. PostgreSQL 16 with pgvector and PostGIS, and a jobs table as the queue: one service; the
   queue has lower peak throughput than a dedicated broker.

## Decision
Option 2. Workers claim jobs with `SELECT … FOR UPDATE SKIP LOCKED`. Schema changes go through
Alembic migrations, starting with the first tables.

## Consequences
One service to secure and back up, and a job can be claimed in the same transaction as its
data. The repo builds its own small image: the official PostgreSQL 16 image plus both extensions
from the PostgreSQL project's package repository. The database publishes no host port (SR-7). A
separate broker needs a measured need and a new ADR.
