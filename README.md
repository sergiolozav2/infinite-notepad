# Infinite Notepad

Phoenix 1.8 application with Ash, AshPostgres, React, TypeScript, Inertia,
Tailwind CSS, and DaisyUI.

## Local setup

The repository includes a ready-to-use `.env`. On a fresh clone, create it from
the checked-in template:

```bash
cp .env_sample .env
```

Start PostgreSQL and set up the application:

```bash
docker compose up -d
mix setup
```

PostgreSQL is exposed on port `5433` by default to avoid conflicts with a local
installation on `5432`. Change `POSTGRES_PORT` in `.env` if needed.

To start your Phoenix server:

- Start Phoenix with `mix phx.server` or `iex -S mix phx.server`.

Visit [`localhost:4000`](http://localhost:4000) for the React/Inertia app.
Phoenix serves the backend and starts the TypeScript, React, and CSS watchers
automatically in development.

## Checks

```bash
mix precommit
cd assets && npm exec tsc -- --noEmit
```

Ready to run in production? Please [check our deployment guides](https://phoenix.hexdocs.pm/deployment.html).

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://phoenix.hexdocs.pm/overview.html
* Docs: https://phoenix.hexdocs.pm
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
