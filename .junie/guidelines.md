# Project Guidelines — MovieParlor

These guidelines help contributors (and Junie) understand how to work with the MovieParlor codebase, how to run and test it locally, and what standards to follow when proposing changes.

## Project Overview

MovieParlor is a Ruby on Rails application for discovering and rating movies. It includes an integration with the OMDb API for importing movie details.

Key characteristics:
- Framework: Ruby on Rails
- Views: ERB templates under `app/views`
- Styling: Tailwind CSS (via Rails/Tailwind integration) under `app/assets/tailwind` and `app/assets/stylesheets`
- Business logic: service objects under `app/services` (e.g., `omdb_import.rb`)
- Tests: Rails’ default Minitest under `test/`

### Important Paths
- `app/controllers` — Web controllers (e.g., `movies_controller.rb`, `omdb_controller.rb`).
- `app/models` — Active Record models (e.g., `rating.rb`).
- `app/views` — ERB templates (e.g., `app/views/movies`, `app/views/omdb`).
- `app/services` — Plain Ruby service objects (e.g., `omdb_import.rb` for OMDb ingestion).
- `app/assets` — Tailwind, stylesheets, images.
- `config/routes.rb` — Route definitions.
- `db/migrate` — Database migrations.
- `test` — Minitest tests (controllers, models, integration, system, etc.).

### OMDb Integration
The app can import movie data from the OMDb API using a service in `app/services/omdb_import.rb`. Set an API key via environment variable when needed:
- `OMDB_API_KEY` — your OMDb API key (free keys available at http://www.omdbapi.com/).

Controllers and views under `app/controllers/omdb_controller.rb` and `app/views/omdb/` provide UI/endpoints related to OMDb lookups/imports.

## Local Development

Prerequisites:
- Ruby (matching the project’s Gemfile), Bundler
- SQLite3 (for default development/test DB)

Initial setup (PowerShell on Windows):
```
bundle install
bin/rails db:setup
```

Start the app (choose one):
```
# Procfile.dev present — use Rails bin/dev if available
bin/dev

# Or the standard Rails server
bundle exec rails server
```

If using OMDb features, ensure `OMDB_API_KEY` is set in your environment before starting the server.

## Running Tests

- Run the full test suite:
```
bundle exec rails test
```

- Run a subset (examples):
```
bundle exec rails test test/models
bundle exec rails test test/controllers/movies_controller_test.rb
```

Continuous testing is encouraged when changing Ruby code, controllers, models, or services.

## Build/Run Expectations for Contributions (Junie’s Rules of Thumb)

- If you change Ruby code (controllers, models, services, helpers):
  - Run the relevant tests locally before submitting.
- If you change views (ERB), CSS, or static assets only:
  - Tests are optional unless templates include helper logic; do a quick manual check in the browser if possible.
- If you touch routes or database migrations:
  - Run tests and, if applicable, `bin/rails db:migrate` in development.
- Do not perform heavy refactors unless requested; keep changes minimal and focused.

## Code Style & Conventions

- Follow Rails conventions and mirror the existing style in the touched files.
- Ruby:
  - 2-space indentation, no tabs
  - Snake_case for methods/variables, CamelCase for classes/modules
  - Prefer early returns and small, focused methods
- ERB:
  - Keep view logic minimal; move business logic to helpers or services
- CSS/Tailwind:
  - Prefer utility classes; co-locate component-specific styles when needed

If RuboCop or additional linters get added later, prefer their recommendations. Until then, adhere to idiomatic Rails/Ruby practices visible in the current codebase.

## Environment & Secrets

- Use environment variables for credentials and API keys (e.g., `OMDB_API_KEY`).
- Do not commit secrets to the repository.

## Docker (optional)

A `Dockerfile` exists. If you prefer containers, you can build and run the app with Docker using standard Rails container practices. Compose is not required; follow your local workflow.

## Support

- For new features, add tests when feasible.
- For bug fixes, include a minimal reproduction scenario and add/adjust tests to prevent regressions.

When in doubt, keep changes small and align with the patterns already present in the repository.
