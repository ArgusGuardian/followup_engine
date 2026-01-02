# Docker Setup for Follow Engine

## Prerequisites

- Docker (version 20.10+)
- Docker Compose (version 2.0+)

## Quick Start

### 1. Build and Start All Services

```bash
docker-compose up --build
```

This will start:
- PostgreSQL database (port 5432)
- Redis (port 6379)
- Rails web server (port 3000)
- Sidekiq worker

### 2. Access the Application

Open your browser and navigate to:
```
http://localhost:3000
```

## Common Commands

### Start Services (Detached Mode)
```bash
docker-compose up -d
```

### Stop Services
```bash
docker-compose down
```

### View Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f web
docker-compose logs -f sidekiq
docker-compose logs -f postgres
docker-compose logs -f redis
```

### Run Rails Commands

```bash
# Rails console
docker-compose exec web bundle exec rails console

# Database migrations
docker-compose exec web bundle exec rake db:migrate

# Create database
docker-compose exec web bundle exec rake db:create

# Seed database
docker-compose exec web bundle exec rake db:seed

# Drop and recreate database
docker-compose exec web bundle exec rake db:drop db:create db:migrate db:seed
```

### Run Rails Runner Scripts

```bash
docker-compose exec web bundle exec rails runner "puts Brand.count"
```

### Access Bash Shell

```bash
# Web container
docker-compose exec web bash

# Sidekiq container
docker-compose exec sidekiq bash
```

### Restart Specific Service

```bash
docker-compose restart web
docker-compose restart sidekiq
```

### Check Service Status

```bash
docker-compose ps
```

### View Sidekiq Web UI

The Sidekiq web UI should be available at:
```
http://localhost:3000/sidekiq
```

## Database Operations

### Reset Database
```bash
docker-compose exec web bundle exec rake db:reset
```

### Clear All Data
```bash
docker-compose exec web bundle exec rails runner "
WorkflowEnrollment.destroy_all
InteractionLog.destroy_all
Campaign.destroy_all
ListMembership.destroy_all
Contact.destroy_all
ContactList.destroy_all
Template.destroy_all
Carrier.destroy_all
Brand.destroy_all
"
```

### Clear Sidekiq Queues
```bash
docker-compose exec web bundle exec rails runner "
require 'sidekiq/api'
Sidekiq::Queue.all.each(&:clear)
Sidekiq::ScheduledSet.new.clear
Sidekiq::RetrySet.new.clear
Sidekiq::DeadSet.new.clear
puts '✓ Sidekiq queues cleared!'
"
```

## Troubleshooting

### Port Already in Use

If you get an error that port 3000, 5432, or 6379 is already in use:

1. Stop the local services:
```bash
# Stop local Rails
pkill -f "rails server"

# Stop local PostgreSQL (if running)
sudo systemctl stop postgresql

# Stop local Redis (if running)
sudo systemctl stop redis
```

2. Or change the ports in `docker-compose.yml`:
```yaml
ports:
  - "3001:3000"  # Use 3001 instead of 3000
```

### Rebuild Containers

If you've made changes to Gemfile or Dockerfile:
```bash
docker-compose down
docker-compose build --no-cache
docker-compose up
```

### Remove All Volumes (Fresh Start)

⚠️ This will delete all data!
```bash
docker-compose down -v
docker-compose up --build
```

### Database Connection Issues

If Rails can't connect to PostgreSQL:
```bash
# Check if PostgreSQL is healthy
docker-compose ps

# View PostgreSQL logs
docker-compose logs postgres

# Recreate the database
docker-compose exec web bundle exec rake db:drop db:create db:migrate
```

## Production Deployment

For production, create a `docker-compose.prod.yml`:

```yaml
version: '3.8'

services:
  web:
    environment:
      RAILS_ENV: production
      SECRET_KEY_BASE: your_secret_key_here
    command: bundle exec puma -C config/puma.rb
```

Run with:
```bash
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

## Architecture

```
┌─────────────────┐
│   Browser       │
│  (Port 3000)    │
└────────┬────────┘
         │
┌────────▼────────────────────────────────┐
│   Docker Network (follow_engine_network) │
│                                          │
│  ┌──────────┐  ┌──────────┐  ┌────────┐│
│  │   Web    │  │ Sidekiq  │  │ Redis  ││
│  │ (Rails)  │  │ (Worker) │  │        ││
│  │ Port:3000│  │          │  │Port:6379│
│  └─────┬────┘  └────┬─────┘  └────────┘│
│        │            │                   │
│        └────────┬───┘                   │
│                 │                       │
│         ┌───────▼────────┐              │
│         │   PostgreSQL   │              │
│         │   (Database)   │              │
│         │   Port: 5432   │              │
│         └────────────────┘              │
└──────────────────────────────────────────┘
```

## Environment Variables

All environment variables are defined in `docker-compose.yml` and can be overridden with a `.env` file:

```env
DATABASE_HOST=postgres
DATABASE_USER=postgres
DATABASE_PASSWORD=your_secure_password
REDIS_URL=redis://redis:6379/0
RAILS_ENV=development
```
