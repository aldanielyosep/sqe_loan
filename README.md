# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Optional MongoDB Backend (Learning Setup)

This project defaults to ActiveRecord/PostgreSQL. For learning, you can run loan persistence with MongoDB by using a repository adapter switch.

### 1) Start MongoDB via Docker Compose

```bash
docker compose up -d mongo
```

Mongo credentials in this setup:
- Username: `root`
- Password: `rootpass`
- Port: `27017`

### 2) Install gems

```bash
bundle install
```

### 3) Switch loan repository backend to Mongo

```bash
export LOAN_REPOSITORY_BACKEND=mongo
export MONGODB_URI='mongodb://root:rootpass@localhost:27017/sqe_development?authSource=admin'
```

Then run Rails as usual.

### 4) Switch back to ActiveRecord backend

```bash
unset LOAN_REPOSITORY_BACKEND
```

### Notes
- The Mongo backend is intended for learning abstraction and adapter patterns.
- `approve` uses optimistic-style conflict checks with `lock_version` in Mongo.
- `reject` uses an in-process mutex lock in the Mongo adapter for demo purposes only.
