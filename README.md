# Pokemon TCG Arbitrage POC

This repository is a proof of concept for acquiring, holding, transforming, and selling Pokemon TCG inventory. The four core inventory categories are **sealed products**, **raw single cards**, **graded cards**, and **bulk cards**. A custom casual deck is finished stock assembled from bulk, not another core category.

## Project map

```text
configs/              Runtime configuration
data/sales/            Source Collectr sales export (kept unchanged)
data/warehouse/        Local SQLite database location
docs/architecture.md  System boundaries and data flow
docs/workflows.md     Acquisition, grading, deck, and sale rules
docs/erd.md           Entity relationship diagram and invariants
sql/schema.sql        POC database schema matching the ERD
src/                  Existing Python prototypes; persistent workflows are not implemented yet
tests/                Existing prototype tests
Pokemon_TCG_Monetization_Investment_Framework.pdf
                      Business framework and POC refinements
```

## Inventory rule

Register a purchase batch once. At intake, allocate any individually valuable cards to raw-single lots and put the remaining usable cards into one pooled bulk lot for deck production. Assemble repeatable deck recipes from that bulk; each build transfers quantity and cost into finished-deck stock. Sending a raw single for grading and assembling a deck are inventory conversions, not sales. Cash returns when a sale is paid.

Collectr remains useful for individually tracked cards and sales history. The local POC ledger is the source of truth for pooled bulk, custom deck builds, cost transfers, and cash timing. Categories are lot data values rather than separate folders, so a card can move from raw to graded without losing its lineage. The supplied CSV contains completed sales, not an active inventory snapshot.

See [architecture](docs/architecture.md), [workflow rules](docs/workflows.md), and the [ERD](docs/erd.md) before implementing persistent acquisition and inventory operations.
