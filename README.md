# Recipe App API

A production-ready REST API for managing recipes, built with **Django REST Framework**, **PostgreSQL**, **Docker**, and deployed with a free-tier cloud stack (**Railway** + **Neon**).

[![Checks](https://github.com/HusseinAshraf10/Recipe_App_API/actions/workflows/checks.yml/badge.svg)](https://github.com/HusseinAshraf10/Recipe_App_API/actions/workflows/checks.yml)
![Python](https://img.shields.io/badge/Python-3.9-blue)
![Django](https://img.shields.io/badge/Django-4.0-092E20)
![DRF](https://img.shields.io/badge/DRF-3.13-red)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-13-336791)
![Docker](https://img.shields.io/badge/Docker-ready-2496ED)

## Live Demo

| Resource | URL |
| --- | --- |
| **Swagger UI (interactive docs)** | https://recipeappapi-production.up.railway.app/api/docs/ |
| Health check | https://recipeappapi-production.up.railway.app/api/health-check/ |
| OpenAPI schema | https://recipeappapi-production.up.railway.app/api/schema/ |

**Demo account** (for trying the API from Swagger UI):

```text
Email:    demo.recruiter@example.com
Password: DemoPass123!
```

How to try it:
1. Open Swagger UI.
2. Call `POST /api/user/token/` with the demo credentials and copy the returned `token`.
3. Click **Authorize** at the top and enter `Token <your-token>`.
4. Explore the endpoints: list recipes, filter by tags/ingredients, upload an image, etc.

> The demo account can only see and modify its own data.

## Features

- **User management** — register, log in with token authentication, and manage your own profile.
- **Recipes** — full CRUD with title, description, price, cooking time, link, ingredients, tags, and image upload.
- **Tags & ingredients** — CRUD plus an `assigned_only` filter to list only items attached to at least one recipe.
- **Powerful filtering** — filter recipes by multiple tags and/or ingredients in a single request.
- **Image uploads** — validated image uploads served through the API.
- **Per-user isolation** — every user can only access their own recipes, tags, and ingredients.
- **Interactive API docs** — auto-generated OpenAPI schema and Swagger UI via `drf-spectacular`.
- **Validation & error handling** — clear 400/401 responses with field-level errors.
- **Health check endpoint** — ready for cloud platform health probes.
- **Tested & linted** — 64 automated tests and a clean `flake8` run, enforced in GitHub Actions CI.
- **Dockerized** — dev and production Docker Compose stacks, with a multi-stage-ready `Dockerfile` and uWSGI + WhiteNoise for production.

## Tech Stack

| Layer | Technology |
| --- | --- |
| Language | Python 3.9 |
| Framework | Django 4.0, Django REST Framework 3.13 |
| Database | PostgreSQL 13 (Neon serverless Postgres in production) |
| API Docs | drf-spectacular (Swagger UI / OpenAPI 3) |
| Images | Pillow |
| Production server | uWSGI (HTTP mode on Railway, socket mode behind nginx locally) |
| Static files | WhiteNoise |
| Containerization | Docker, Docker Compose |
| Deployment | Railway (Docker, free plan) + Neon Postgres (free tier) |
| CI | GitHub Actions (tests + flake8) |

## API Endpoints

Base URL: `https://recipeappapi-production.up.railway.app`

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `GET` | `/api/health-check/` | No | Health probe |
| `POST` | `/api/user/create/` | No | Register a new user |
| `POST` | `/api/user/token/` | No | Obtain an auth token |
| `GET/PATCH` | `/api/user/me/` | Token | Retrieve / update your profile |
| `GET` | `/api/recipe/recipes/` | Token | List your recipes (supports filters) |
| `POST` | `/api/recipe/recipes/` | Token | Create a recipe |
| `GET` | `/api/recipe/recipes/{id}/` | Token | Recipe details |
| `PUT/PATCH` | `/api/recipe/recipes/{id}/` | Token | Update a recipe |
| `DELETE` | `/api/recipe/recipes/{id}/` | Token | Delete a recipe |
| `POST` | `/api/recipe/recipes/{id}/upload-image/` | Token | Upload a recipe image |
| `GET/POST` | `/api/recipe/tags/` | Token | List / create tags |
| `GET/PATCH/DELETE` | `/api/recipe/tags/{id}/` | Token | Manage a tag |
| `GET/POST` | `/api/recipe/ingredients/` | Token | List / create ingredients |
| `GET/PATCH/DELETE` | `/api/recipe/ingredients/{id}/` | Token | Manage an ingredient |

### Filtering examples

```http
GET /api/recipe/recipes/?tags=1,2
GET /api/recipe/recipes/?ingredients=3,4
GET /api/recipe/recipes/?tags=1&ingredients=3
GET /api/recipe/tags/?assigned_only=1
GET /api/recipe/ingredients/?assigned_only=1
```

### Example: create a recipe

```bash
curl -X POST https://recipeappapi-production.up.railway.app/api/recipe/recipes/ \
  -H "Authorization: Token <your-token>" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Pasta Carbonara",
    "time_minutes": 25,
    "price": "12.50",
    "description": "Classic Roman pasta",
    "tags": [{"name": "Dinner"}, {"name": "Italian"}],
    "ingredients": [{"name": "Pasta"}, {"name": "Eggs"}, {"name": "Pecorino"}]
  }'
```

### Example: upload a recipe image

```bash
curl -X POST https://recipeappapi-production.up.railway.app/api/recipe/recipes/1/upload-image/ \
  -H "Authorization: Token <your-token>" \
  -F "image=@recipe.png"
```

## Architecture

```text
                   ┌─────────────────────────────────────────────┐
  Client / Swagger │  Railway (Docker container, free plan)      │
  ────────────────▶│  uWSGI (HTTP :$PORT) → Django + DRF         │
                   │  WhiteNoise → static files                  │
                   └──────────────────────┬──────────────────────┘
                                          │ sslmode=require
                                          ▼
                   ┌─────────────────────────────────────────────┐
                   │  Neon Postgres (free tier, Frankfurt)       │
                   └─────────────────────────────────────────────┘
```

At container start, `scripts/run.sh` waits for the database, runs `collectstatic`, applies migrations, then starts uWSGI on `$PORT` when running on Railway (or on a socket for nginx in the local production stack).

## Run Locally (Docker Compose)

```bash
git clone https://github.com/HusseinAshraf10/Recipe_App_API.git
cd Recipe_App_API

# Development stack (Django dev server + Postgres)
docker compose up --build
```

The API is available at `http://127.0.0.1:8000/api/docs/`.

To run the test suite and linter:

```bash
docker compose run --rm app sh -c "python manage.py wait_for_db && python manage.py test"
docker compose run --rm app sh -c "flake8"
```

To run the local production stack (uWSGI + nginx + Postgres) on port 8000:

```bash
cp .env.sample .env   # then fill in real values
docker compose -f docker-compose-deploy.yml up -d --build
```

## Environment Variables

| Variable | Description |
| --- | --- |
| `SECRET_KEY` | Django secret key |
| `DEBUG` | `0` in production, `1` for local development |
| `ALLOWED_HOSTS` | Comma-separated allowed hosts (optional in production) |
| `DATABASE_URL` | Full Postgres connection string (used on Railway/Neon) |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS` | Separate DB settings (used by Docker Compose) |
| `DB_SSLMODE` | Optional SSL mode when using separate `DB_*` vars |
| `PORT` | Port to listen on (injected by Railway) |

## Deployment

The project ships with everything needed for a free cloud deployment:

- `Dockerfile` — reproducible image (Python 3.9 Alpine, uWSGI, WhiteNoise-ready).
- `scripts/run.sh` — startup pipeline (wait for DB → collectstatic → migrate → uWSGI).
- `settings.py` — supports `DATABASE_URL`, `RAILWAY_PUBLIC_DOMAIN`/`RENDER_EXTERNAL_HOSTNAME`, proxy SSL headers, and Neon endpoint options.
- `.github/workflows/checks.yml` — runs tests and `flake8` on every push.

**Railway configuration used for this deployment:**

1. Deploy the GitHub repo as a Docker service (Railway auto-detects the `Dockerfile`).
2. Set variables `DATABASE_URL` (Neon connection string) and `SECRET_KEY`.
3. Generate a domain and expose it on target port `8080` (`PORT=8080`).
4. Point the health check to `/api/health-check/`.

> **Note:** Railway's free plan uses an ephemeral filesystem, so uploaded images are cleared on redeploys. Database records persist in Neon. Object storage (e.g. Cloudinary free tier) is a planned addition.

## Project Structure

```text
.
├── app/                    # Django project
│   ├── app/                # Settings, URLs, WSGI
│   ├── core/               # Shared models (User, Recipe, Tag, Ingredient), commands, tests
│   ├── user/               # Authentication endpoints
│   └── recipe/             # Recipes, tags & ingredients APIs
├── proxy/                  # nginx config for local production stack
├── scripts/                # Entrypoint scripts (run.sh)
├── .github/workflows/      # CI pipeline (tests + lint)
├── Dockerfile
├── docker-compose.yml          # Development stack
├── docker-compose-deploy.yml   # Production-style stack
└── requirements.txt
```

## Roadmap

- Persistent image storage with a free object-storage tier.
- Pagination and search on recipe lists.
- Recipe rating and favorites.

## Author

**Hussein Ashraf** — Backend & AI Automation Engineer
- GitHub: [@HusseinAshraf10](https://github.com/HusseinAshraf10)
