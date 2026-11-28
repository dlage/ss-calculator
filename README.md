# SS Calculator

SS Calculator runs on Ruby 4.0.10, Rails 8.1 and PostgreSQL. JavaScript and CSS use esbuild through jsbundling-rails and cssbundling-rails. Bootstrap 4 and Turbolinks are retained to preserve the existing templates and navigation behavior.

## Development and tests

Install Ruby 4.0.10, Node 22 or newer, PostgreSQL and native gem dependencies (`libpq-dev`, `libicu-dev`, `libyaml-dev`, a C/C++ toolchain). `ops/install-ruby.sh` builds the checksum-verified Ruby release under `/opt/ruby/4.0.10` on Ubuntu; run it as root after installing its documented dependencies.

Create a local PostgreSQL role matching your operating-system username, with permission to create disposable test databases. Then run:

```sh
bundle install
npm ci
npm run build
npm run build:css
bundle exec rails db:prepare
bin/check
```

`DATABASE_URL` selects the development or production database. Tests use `TEST_DATABASE_URL` or the local `ss_calculator_test` database, independently of `DATABASE_URL`. Rails tests recreate fixture data; always use a disposable test database. `TEST_WORKERS` defaults to 2.

`bin/check` builds assets, prepares the test schema, checks autoloading and runs model/integration tests covering contribution calculations, table rendering, user/admin authentication and the admin import screen.

For local Docker development, run `docker compose run --rm web bundle exec rails db:prepare` and `docker compose up`. Docker is optional; apps01 runs Apache/Passenger directly inside its Ubuntu LXC.

## Deploy on apps01

The live app uses `/srv/www/ss-calculator-live/current`, the local PostgreSQL database `ss_calculator_live`, and RVM Ruby 4.0.10 with gemset `ss-calculator`. Capistrano connects as `dinis` to `usaserver4.senolage.net` on the existing IP. Use a trusted network or SSH jump host, verify the host key, and make the GitHub SSH agent available to the deployment session.

```sh
bundle exec cap -f Capfile.apps01 apps01 deploy:check
DEPLOY_REF=reviewed-branch-or-commit bundle exec cap -f Capfile.apps01 apps01 deploy
ROLLBACK_RELEASE=verified-release bundle exec cap -f Capfile.apps01 apps01 deploy:rollback
```

The app service account runs builds and checks the database name before migrations. Secrets, uploads and storage are linked from the live shared directory. SassC and FFI only load during asset builds and in development or tests. Apache's Passenger startup service prepares the native extension for the installed Passenger version before the app starts.

See `docs/infrastructure/apps01-production-cutover.md` in the infrastructure repository for host access, permissions and rollback details. Rails retains its 6.0 defaults for compatibility.

## Published reference data

The sourced 2024–2026 tables are in `db/data/tax_references.csv`. After restoring a database or preparing a fresh one, run `bundle exec rails tax_references:import_published`. This fills missing years without overwriting existing values. See [source amounts and future-year policy](db/data/README.md).
