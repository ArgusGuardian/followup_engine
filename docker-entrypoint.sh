#!/bin/bash
set -e

# Remove a potentially pre-existing server.pid for Rails
rm -f /app/tmp/pids/server.pid

# Wait for Postgres to be ready
echo "Waiting for PostgreSQL..."
until PGPASSWORD=$DATABASE_PASSWORD psql -h "$DATABASE_HOST" -U "$DATABASE_USER" -c '\q'; do
  >&2 echo "PostgreSQL is unavailable - sleeping"
  sleep 1
done

echo "PostgreSQL is up - continuing"

# Check if database exists, if not create and migrate
if ! PGPASSWORD=$DATABASE_PASSWORD psql -h "$DATABASE_HOST" -U "$DATABASE_USER" -lqt | cut -d \| -f 1 | grep -qw "$DATABASE_NAME"; then
  echo "Database does not exist. Creating..."
  bundle exec rake db:create
  bundle exec rake db:migrate
  bundle exec rake db:seed
else
  echo "Database exists. Running migrations..."
  bundle exec rake db:migrate
fi

# Execute the container's main process
exec "$@"
