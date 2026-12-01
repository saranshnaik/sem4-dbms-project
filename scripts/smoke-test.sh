#!/bin/sh
# Smoke test: start web + MySQL, check the home page, seeded data, register + login (bcrypt, JWT, MySQL) and the non-root user.
set -eu

PROJECT="${PROJECT:-tutor-smoke}"
PORT="${TUTOR_PORT:-3300}"
export TUTOR_PORT="$PORT"
dc() { docker compose -p "$PROJECT" "$@"; }
cleanup() { dc down -v >/dev/null 2>&1 || true; }
trap cleanup EXIT

[ "${SKIP_BUILD:-0}" = "1" ] || docker build -t tutor-web:local .
dc up -d --wait --wait-timeout 300

code="$(curl -s -w '%{http_code}' "http://127.0.0.1:$PORT/" | tail -c 3)"
[ "$code" = "200" ] || { echo "FAIL: GET / returned $code"; dc logs web | tail -20; exit 1; }

subjects="$(curl -s "http://127.0.0.1:$PORT/api/subjects")"
printf '%s' "$subjects" | grep -q "Biology" || { echo "FAIL: /api/subjects did not return seeded subjects: $subjects"; exit 1; }

H='Content-Type: application/json'
curl -s -X POST "http://127.0.0.1:$PORT/api/auth/register" -H "$H"   -d '{"username":"smokeuser","firstName":"Smoke","lastName":"Test","email":"smoke@example.com","password":"Passw0rd!","role":"student"}'   | grep -q "User registered successfully" || { echo "FAIL: register"; exit 1; }
curl -s -X POST "http://127.0.0.1:$PORT/api/auth/login" -H "$H"   -d '{"email":"smoke@example.com","password":"Passw0rd!"}'   | grep -q "Login successful" || { echo "FAIL: login"; exit 1; }

uid="$(dc exec -T web id -u)"
[ "$uid" != "0" ] || { echo "FAIL: web runs as root"; exit 1; }

echo "PASS: smoke test (web uid=$uid)"
