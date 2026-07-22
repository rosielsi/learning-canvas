# Learning Canvas

Spring Boot + Kotlin + Thymeleaf + Tailwind CSS + PostgreSQL

## Prerequisites

| Tool       | Install                          |
|------------|----------------------------------|
| Java 21    | `choco install temurin21`        |
| PostgreSQL | `choco install postgresql`       |
| Node.js    | `choco install nodejs`           |
| Make       | `choco install make`             |

## Quick Start

```powershell
# 1. Install Tailwind dependencies
make install

# 2. Create the database
make db-create

# 3. Build CSS and run the app (Flyway migrates on startup)
make run
```

App will be at **http://localhost:3000**

## Available Make Commands

| Command          | Description                                              |
|------------------|----------------------------------------------------------|
| `make help`      | Show all commands                                        |
| `make install`   | Install npm dependencies (Tailwind)                      |
| `make css`       | Build Tailwind CSS (minified)                            |
| `make css-watch` | Watch & rebuild CSS on file changes                      |
| `make run`       | Build CSS + start Spring Boot                            |
| `make dev`       | Start with DevTools (auto-restart)                       |
| `make build`     | Build production JAR                                     |
| `make test`      | Run tests                                                |
| `make clean`     | Clean build artifacts                                    |
| `make db-create` | Create PostgreSQL database                               |
| `make db-drop`   | Drop PostgreSQL database                                 |
| `make db-refresh`| Drop + recreate DB (fresh start)                         |
| `make db-seed`   | Seed database with sample data from `db/seed.sql`        |
| `make db-table NAME=xxx` | Create a new timestamped migration file         |
| `make migrate`   | Run Flyway migrations (happens on bootRun)               |
| `make migrate-info` | Show Flyway migration status                          |
| `make lint`      | Run checks                                               |

## Database

### Migrations

Flyway runs migrations automatically on app startup from `src/main/resources/db/migration/`.

To create a new migration (e.g. a new table):

```powershell
make db-table NAME=create_courses
```

This generates a timestamped file like `V20250722131500__create_courses.sql` in the migrations folder. Write your SQL there, then `make run` to apply.

### Seeding

```powershell
make db-seed
```

Runs `src/main/resources/db/seed.sql` against the database. Default seeded users:

| Email               | Password      | Role  |
|---------------------|---------------|-------|
| admin@example.com   | password123   | ADMIN |
| user@example.com    | password123   | USER  |

### Refresh (reset everything)

```powershell
make db-refresh
make run        # re-applies all migrations
make db-seed    # re-seed sample data
```

## Project Structure

```
src/main/
├── kotlin/com/example/learning_canvas/
│   ├── LearningCanvasApplication.kt
│   ├── config/SecurityConfig.kt
│   └── controller/HomeController.kt
├── resources/
│   ├── application.properties
│   ├── db/
│   │   ├── migration/V1__init.sql   ← Flyway migrations
│   │   └── seed.sql                 ← Sample data
│   ├── static/
│   │   ├── css/input.css            ← Tailwind source
│   │   └── js/app.js               ← Vanilla JS
│   └── templates/index.html         ← Thymeleaf
tailwind.config.js
package.json
Makefile
```

## Configuration

- **DB Name:** `learning_canvas`
- **DB User:** `postgres` (configure in `application.properties`)
- **DB Password:** uses `DB_PASSWORD` env var, defaults to `your db password`
- **Port:** `3000`
