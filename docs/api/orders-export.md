# Order export API

`exportOrderCsv(orders, filter?)` returns the order report as CSV.

## Filter

- `placedFrom` — optional ISO-8601 instant; includes orders placed at or after it.
- `placedTo` — optional ISO-8601 instant; includes orders placed at or before it.
- Omit the filter (or both fields) to export every order.

## CSV shape

Header: `order_id,customer_id,region,placed_at,sku,quantity,unit_price_cents`
One row per order line. Same shape as `toCsv`.

  <!-- produced-by: Lab 01 — issue-to-pr -->
