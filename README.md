# FreshMart Inventory

FreshMart is a web app that replaces a grocery chain's Excel inventory sheets with one shared system. I built it for the feature[23] coding exercise. It's a Spring Boot API and a PostgreSQL database in Docker, with a React front end.

The client, FreshMart Grocery, runs four stores in Springfield, Colorado. Each store kept its stock in its own spreadsheet, so low stock, expiring food and counts across stores were hard to see. The original brief, the client's sample spreadsheet, my requirements plan and the wireframe are in [`knowledge-repo/`](knowledge-repo/).

## Run it

You need Docker and Node.js 20 or later.

1. Start the database and API from the repo root. The first build downloads the Maven dependencies, so it's the slow one.

   ```bash
   docker compose up -d --build
   ```

2. Start the web app.

   ```bash
   cd freshmart/web
   npm ci
   npm run dev
   ```

3. Open [localhost:5173](http://localhost:5173).

The API runs on port 8080, and its Swagger docs are at [localhost:8080/swagger-ui.html](http://localhost:8080/swagger-ui.html). To start over with fresh data, run `docker compose down -v`, then step 1 again.

To work on the API outside Docker, `scripts/start-dev.sh` runs Postgres in Docker and the API and web app on your machine. It needs Java 21 and Maven, and Ctrl+C stops all three.

## What you'll see

The app opens on the Downtown store (101) with 16 products, seeded so each state shows up:

- **Low stock:** Whole Milk and Ground Beef are at or under their reorder threshold.
- **On sale:** Bananas are 29% off, $0.69 to $0.49, the same sale as the client's spreadsheet. Strawberries are 25% off.
- **Expiring soon:** Strawberries, Ground Beef and Sourdough expire within four days of when the database was created. A product's page flags food that expires within seven days.

The **Dev: Manager** toggle in the header turns on manager mode, which adds a store picker for the other three stores.

## How it works

One inventory read, in call order:

1. The React app in `freshmart/web` calls `/api/stores/{storeId}/inventory`. Vite forwards anything under `/api` to port 8080.
2. The Spring Boot API in `freshmart/api` takes it through a controller and a service to JPA.
3. PostgreSQL holds a shared product catalog and a separate inventory row per store. That row carries the count and the store's sale, stored as percent off, so a sale at one store doesn't touch the others.

Receiving stock, selling and adjusting each write a row to `transactions` with its type (`RECEIVE`, `SALE` or `ADJUSTMENT`), the user and a note. Flyway runs the migrations in `freshmart/api/src/main/resources/db/migration` at startup, and Hibernate only validates, so the schema changes only through a new migration.

## Decisions and limits

- **Auth is stubbed.** Every request runs as `manager_downtown`. Login and roles from the plan aren't built.
- **Multi-store is scoped down.** Every store-level call carries its `storeId`, and the store picker stands in for real roles until auth lands. [The ADR](freshmart/docs/adr-epic06-multistore-downscope.md) has the reasoning.
- **Deleting a product archives it** for that store only. The catalog row stays.
- **Not built from the plan yet:** suggested discounts for expiring food, sales velocity (the product page shows a placeholder) and reporting.
- **Tests are thin.** `mvn test` covers sale pricing and the product mapping. The web app has none, so its checks are `npm run lint` and `npm run build`.

## Repo layout

| Path | What's there |
| --- | --- |
| `freshmart/api` | Spring Boot 3.2 API on Java 21, with Flyway migrations |
| `freshmart/web` | React 19, TypeScript, Vite 6 and Tailwind 4 |
| `freshmart/docs` | Design decisions |
| `knowledge-repo` | The exercise brief, sample data, requirements plan and wireframe |
| `scripts` | `start-dev.sh` for running outside Docker |
| `AGENTS.md` | Commands and constraints for coding agents |

🤖 Co-written with [Claude Code](https://claude.com/claude-code)
