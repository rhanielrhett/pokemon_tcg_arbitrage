# Acquisition and inventory workflows

## 1. Purchase and receive

Record one acquisition batch with source, purchase date, total paid, currency, and notes. Sort or sample the purchase before finalizing child lots: identify the few cards worth tracking individually as raw-single lots, then put the remaining usable cards into a pooled bulk lot for decks. Sealed products may have multiple units per lot; raw and graded singles are one physical card per lot so condition and grading lineage stay clear. Sum of purchased-lot cost allocations must equal the batch total.

At intake, confirm quantity, card condition or seal integrity, and location. A bought lot moves from `IN_TRANSIT` to `ON_HAND`. The source purchase date remains attached to the batch for holding-time analysis.

## 2. Bulk intake without card-by-card entry

Count or estimate usable cards after the individually tracked singles are separated, and label the physical bin with the bulk lot ID. Use the lot's remaining cost divided by remaining cards as the simple POC unit cost. Mark a count as estimated until verified; reconcile quantity and remaining cost after sorting. The bulk category is consumed only by deck builds; its ordinary cards stay unitemized. Because the split between singles and bulk is a cost-allocation choice, review purchase profitability at the batch level as well as at the deck level.

## 3. Raw card to graded card

Only a one-card raw lot can enter a grading job. Mark it `IN_GRADING` while the card is away. Record submission, return, result, grading fee, and shipping. If graded, close the raw lot and create a `GRADED` lot with transferred card basis and attributable grading outlay. If it returns ungraded, keep the raw lot and record the outlay for performance analysis. No sale occurs at submission or return.

## 4. Bulk to custom casual decks

Define a versioned recipe with its actual card list and quantities once. Build and verify physical decks before listing them; unitemized bulk cannot promise a specific unbuilt deck. A deck build records the recipe, build count, source bulk lot(s), number of cards consumed, transferred cost, packaging cost, and assembly time. The build reduces bulk stock and creates one `DECK` finished-stock lot. A changed card list requires a new recipe version.

## 5. Sale, cash, and reconciliation

Each sale line names the lot and quantity sold, so partial sealed, bulk, or deck-lot sales leave the remainder in inventory. Record gross proceeds and consumed cost on the line; record platform fees and shipping on the sale. Keep sale date separate from cash-received date. Only paid sales release cash for the capital forecast.

At regular stocktake, compare physical counts with lot balances and investigate differences. Before accepting a new purchase, compare its intended holding window with budget, available cash, reserve, and conservative expected sale dates. Review forecast versus actual time to cash after each completed sale.

The [ERD](erd.md) and [schema](../sql/schema.sql) define the records needed for these steps. Persistent workflow code is a later implementation step.
