# Performance: Orders list

Status: baseline measured (before additional indexes). "After" columns pending.

## Setup

- Data: 501,000 orders, 1,502,113 order items (seeded with `seed 450000` on top of 51,000).
- API: `dotnet run -c Release`, SQL Server 2025 in Docker.
- Machine: Intel Core i5-10300H @ 2.50 GHz (4 cores, 8 threads), 15.8 GB RAM, Docker 29.9.3 (Docker Desktop, limit 8 CPUs and 7.49 GB memory).
- Tool: `scripts/bench-orders.sh` (curl, 10 runs per scenario, median and worst).
- Warm: 1 warm-up request per scenario, second full pass recorded.
- Cold: first pass right after `docker compose restart sqlserver`, no warm-up.
  Only the first request is truly cold, so the cold worst column is the meaningful one.
- Filter date range: 2026-09-02 to 2026-10-02.
- Customer filter: CustomerId 2734 (143 orders).
- Search customer name: prefix `Darman` (matches Darman, Darmanto, ...; 2,366 rows).
- Search order number: prefix `ORD-202606` (41,177 rows).
- Combined: status=Completed, date range, sort totalAmount:desc, page 2 (34,030 rows).
- Note: the first deep-page measurement right after seeding was 1522 ms median
  (cache not yet populated). It is not a cold-restart number.
- The two BRD indexes on Orders, (Status, CreatedAt DESC) and (CustomerId, CreatedAt DESC), already existed when the baseline was measured (created in the Sprint 1 migration).

## Results

All values in ms.

| Scenario                | Before warm median | Before warm worst | Before cold median | Before cold worst | After warm median | Change |
| ----------------------- | ------------------ | ----------------- | ------------------ | ----------------- | ----------------- | ------ |
| Default page            | 178                | 208               | 144                | 2561              |                   |        |
| Deep page (page 10000)  | 230                | 281               | 216                | 252               |                   |        |
| Sort createdAt desc     | 166                | 170               | 146                | 182               |                   |        |
| Sort orderNumber asc    | 74                 | 110               | 61                 | 78                |                   |        |
| Sort status asc         | 225                | 312               | 272                | 370               |                   |        |
| Sort totalAmount desc   | 214                | 221               | 235                | 260               |                   |        |
| Sort customerName asc   | 320                | 489               | 439                | 688               |                   |        |
| Filter status=Completed | 151                | 177               | 118                | 209               |                   |        |
| Filter date range       | 105                | 126               | 70                 | 170               |                   |        |
| Filter customerId=2734  | 8                  | 9                 | 8                  | 24                |                   |        |
| Search order number     | 383                | 467               | 394                | 604               |                   |        |
| Search customer name    | 240                | 348               | 229                | 262               |                   |        |
| Combined                | 42                 | 45                | 35                 | 90                |                   |        |

Slowest candidates for the index work: search order number, sort customerName,
search customer name, sort status, sort totalAmount, and deep page (cold).

## What I changed

TODO

## Trade-offs

TODO
