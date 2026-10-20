# Architecture

## Inventory paths

```mermaid
flowchart LR
    A[Purchase batch] --> S[Sealed lot]
    A --> R[Raw single lot]
    A --> G[Purchased graded lot]
    A --> B[Bulk lot]
    R -->|submit and receive grade| G
    B -->|consume recipe cards| D[Finished custom deck lot]
    S --> X[Sale and cash receipt]
    R --> X
    G --> X
    D --> X
```

The four core inventory categories are sealed, raw single, graded, and bulk. `DECK` is a finished-stock kind created by assembly, so it is tracked in inventory and can be sold without being treated as a fifth core category.

## System boundaries

| Area | Responsibility |
| --- | --- |
| Collectr export | Historical sales and individually tracked card observations. Preserve the source CSV. |
| Acquisition | One batch per purchase; total paid, date, source, and allocated purchased lots. |
| Inventory | Lot quantities, cost basis, condition, location, and availability. The bulk category stays pooled and feeds decks only. |
| Grading | One raw single submitted; record outcome and fees, then transfer its basis to a graded lot if graded. |
| Deck assembly | One versioned recipe; each build consumes bulk cards and creates finished decks. |
| Sales | Sale lines consume lots; record fees and the separate cash-received date. |
| Portfolio view | Budget, cash reserve, inventory at cost, and expected cash-return windows. |

The canonical data contract is [the ERD](erd.md) and [SQLite schema](../sql/schema.sql). The current Python files in `src/` are prototypes; they do not yet persist these transitions.

## Cost and holding-time lineage

- Allocate the full acquisition-batch cost across its purchased lots. Do not create zero-cost inventory merely because a card came from a paid bulk lot.
- Grading results and deck builds move cost from source stock to output stock. They create no realized profit.
- A sale records the exact source lot and quantity. Net realized profit uses gross proceeds less selling costs and the consumed lot basis.
- The capital clock starts at the originating purchase date and ends when sale cash is received. A grading return or deck assembly date starts a new processing stage, not a new capital clock. For a deck using several bulk lots, retain each source lot's cost and purchase date.

See [workflow rules](workflows.md) for the minimum manual steps and checks.
