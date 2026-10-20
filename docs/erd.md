# POC entity relationship diagram

The four core inventory categories are `SEALED`, `RAW_SINGLE`, `GRADED`, and `BULK`. `DECK` is a finished-stock kind created by assembly. `inventory_lots` holds both acquired and derived stock. Directly purchased graded cards link to an acquisition batch; graded results link to a raw lot through a grading job.

```mermaid
erDiagram
    ACQUISITION_BATCHES o|--o{ INVENTORY_LOTS : buys
    INVENTORY_LOTS ||--o| GRADING_JOBS : submitted_raw
    INVENTORY_LOTS ||--o| GRADING_JOBS : graded_result
    DECK_RECIPES ||--o{ DECK_RECIPE_CARDS : contains
    DECK_RECIPES ||--o{ DECK_BUILDS : used_by
    INVENTORY_LOTS ||--o| DECK_BUILDS : finished_output
    DECK_BUILDS ||--|{ DECK_BUILD_INPUTS : consumes
    INVENTORY_LOTS ||--o{ DECK_BUILD_INPUTS : source_bulk
    SALES ||--|{ SALE_LINES : contains
    INVENTORY_LOTS ||--o{ SALE_LINES : sold_from

    ACQUISITION_BATCHES {
        text batch_id PK
        text source
        text purchased_on
        text currency
        integer total_cost_minor
    }
    INVENTORY_LOTS {
        text lot_id PK
        text batch_id FK
        text stock_kind
        text item_name
        integer qty_initial
        integer qty_remaining
        integer quantity_is_estimated
        integer initial_cost_minor
        integer remaining_cost_minor
        text created_on
        text status
        text grade_cert_number
    }
    GRADING_JOBS {
        text job_id PK
        text raw_lot_id FK
        text graded_lot_id FK
        integer grading_fee_minor
        text outcome
    }
    DECK_RECIPES {
        text recipe_id PK
        text name
        integer version
    }
    DECK_RECIPE_CARDS {
        text recipe_id PK
        text card_key PK
        integer qty_per_deck
    }
    DECK_BUILDS {
        text build_id PK
        text recipe_id FK
        text output_lot_id FK
        integer deck_count
        integer packaging_cost_minor
    }
    DECK_BUILD_INPUTS {
        text build_id PK
        text bulk_lot_id PK
        integer cards_used
        integer cost_transferred_minor
    }
    SALES {
        text sale_id PK
        text sold_on
        text cash_received_on
        integer fees_minor
        integer shipping_minor
    }
    SALE_LINES {
        text sale_line_id PK
        text sale_id FK
        text lot_id FK
        integer qty_sold
        integer gross_minor
        integer cost_basis_minor
    }
```

## Rules that matter

1. The sum of directly purchased lot costs equals the acquisition batch total. At intake, individually tracked singles and the remaining deck-only bulk pool are separate child lots. Derived lots receive cost through a grading job or deck build.
2. A raw or graded single has quantity one. Sealed, bulk, and finished-deck lots can hold multiple units.
3. A conversion deducts source quantity and cost and creates or funds output stock in the same database transaction. Assembly and grading do not recognize profit.
4. Sale lines deduct quantity and cost from the named lot. Cash is available for reinvestment on `cash_received_on`, not simply `sold_on`.
5. Recipe cards describe the finished deck. A build confirms that actual physical decks match that recipe version; bulk does not need a card-by-card catalog.
6. Holding time follows cost back to its acquisition batch. For multi-batch decks, keep each build input's source batch and cost so capital-days can be calculated without resetting the clock at assembly.

Money is stored as integer minor currency units (for example, centavos) to avoid floating-point rounding. The schema defines storage and basic constraints; workflow code must enforce cross-row quantity and cost reconciliations.
