# TutorConnect

A web app where students find tutors by subject, view profiles and book sessions, and tutors manage their profile and booking requests.

[![docker](https://github.com/saranshnaik/sem4-dbms-project/actions/workflows/docker.yml/badge.svg)](https://github.com/saranshnaik/sem4-dbms-project/actions/workflows/docker.yml)
![JavaScript](https://img.shields.io/badge/language-JavaScript-F7DF1E)
![Next.js](https://img.shields.io/badge/Next.js-14-black)
![Docker](https://img.shields.io/badge/docker-compose-2496ED)

## Demo

Screenshot: N/A (not captured yet). A real API response from the running stack (`GET /api/subjects`, data loaded from `tutor_db.sql`):

```json
{"subjects":[{"id":4,"name":"Biology","tutorCount":0},{"id":10,"name":"Business Studies","tutorCount":1}, "..."]}
```

## Problem

Students find it hard to see which tutors teach a subject and when to book them, and tutors have no single place to receive and answer requests. TutorConnect keeps users, subjects, tutor profiles and booking requests in a relational database and exposes them through a web UI. It was built for the course CS206 (Database Management Systems).

## Features

- Student and tutor registration and login (bcrypt password hashing, JWT tokens)
- Tutor profile setup and the subjects each tutor teaches
- Browse subjects and tutors, open a tutor's profile
- Create booking requests and move them through the statuses pending, accepted, declined, completed and cancelled (the status route enforces who may change what)
- Separate student and tutor dashboards

## Architecture

```mermaid
flowchart LR
    B[Browser] --> P["Next.js pages<br/>(student / tutor dashboards, tutors, subjects)"]
    P --> A["API routes /api/*<br/>auth, tutors, subjects, bookings"]
    A --> J[JWT check]
    A --> D["lib/db.js<br/>mysql2 pool"]
    D --> M[("MySQL 8.4<br/>users, tutor_profiles, subjects,<br/>tutor_subjects, booking_requests")]
```

Pages are rendered by Next.js; each page calls an API route, which checks the JWT where needed and runs SQL through one shared `mysql2` pool. The schema has five tables, defined in `tutor_db.sql`.

## Tech stack

| Part | Choice |
|---|---|
| Web | Next.js 14.1.3, React 18, Tailwind CSS 3 |
| API | Next.js API routes, `jsonwebtoken`, `bcrypt` |
| Database | MySQL 8 (Docker uses 8.4), `mysql2` |
| Runtime | Node 22 (`node:22-slim`), non-root user (uid 10001) |
| Docker | multi-stage image (about 880 MB) + `compose.yaml` with `web` and `db` |
| CI | GitHub Actions: build, start web + MySQL, smoke test on push, pull request and monthly |

## Quickstart (Docker)

```bash
git clone https://github.com/saranshnaik/sem4-dbms-project.git && cd sem4-dbms-project
docker build -t tutor-web:local .
docker compose up
```

Open http://localhost:3000. The first start loads `tutor_db.sql` (schema and sample rows) into MySQL; data lives in the `dbdata` volume (`docker compose down -v` resets it). Defaults are for local use only; override with `TUTOR_DB_PASSWORD`, `TUTOR_DB_ROOT_PASSWORD`, `TUTOR_JWT_SECRET` and `TUTOR_PORT` (see `.env.example`).

Smoke test (builds, starts both services, checks the home page, seeded data, register + login and the non-root user):

```bash
sh scripts/smoke-test.sh
```

## Local development (without Docker)

Needs Node 18.17+ (Docker uses 22) and MySQL 8.

```bash
cp .env.example .env        # then edit the database values and JWT_SECRET
mysql -u root -p < tutor_db.sql
npm install
npm run dev
```

The app reads `AZURE_DB_HOST`, `AZURE_DB_USER`, `AZURE_DB_PASSWORD`, `AZURE_DB_NAME` and `JWT_SECRET` (the `AZURE_` prefix is historical; any MySQL server works).

## Project structure

```text
src/pages/            pages (auth, student/tutor dashboards, tutors, subjects) and api/ routes
src/components/       shared UI (forms, navbar, layout)
src/lib/db.js         MySQL connection pool
src/config/jwt.js     token helpers
tutor_db.sql          schema + sample data
Dockerfile            multi-stage build, non-root runtime
compose.yaml          web + MySQL
scripts/smoke-test.sh CI smoke test
```

## Results / metrics

N/A: no evaluation.

## Limitations & roadmap

- A `.env` file is tracked in this repository. Its Azure values look like placeholders and the database values are local defaults, but it also holds a JWT secret; if any value was ever real, change it. The Docker build never copies `.env`.
- The sample users in `tutor_db.sql` have placeholder passwords (not bcrypt hashes), so they cannot log in; register a new account instead.
- Lint is not configured beyond the Next.js default; there are no automated tests beyond the smoke test.
- Roadmap: untrack `.env`, add tests for the booking API, a seed script with real hashed passwords, a screenshot for this README.

## References

- Course CS206, Database Management Systems.
- Next.js, MySQL, Tailwind CSS documentation.
- Author: Saransh.

## License

No license granted; all rights reserved.
