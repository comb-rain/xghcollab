import type { Order } from '../domain/order.js';

const COLUMNS = 'order_id,customer_id,region,placed_at,sku,quantity,unit_price_cents';

// A spreadsheet treats a cell that begins with one of these characters as a
// formula. A leading tab or carriage return is a trigger too, because the
// spreadsheet may skip the whitespace and then evaluate what follows.
const RISKY_PREFIX = /^[=+\-@\t\r]/;

function csvCell(value: string): string {
  const safe = RISKY_PREFIX.test(value) ? `'${value}` : value;
  return /[",\n]/.test(safe) ? `"${safe.replace(/"/g, '""')}"` : safe;
}

export function toCsv(orders: Order[]): string {
  const rows: string[] = [];
  for (const order of orders) {
    for (const line of order.lines) {
      rows.push(
        [
          csvCell(order.id),
          csvCell(order.customerId),
          csvCell(order.region),
          csvCell(order.placedAt),
          csvCell(line.sku),
          csvCell(String(line.quantity)),
          csvCell(String(line.unitPriceCents)),
        ].join(','),
      );
    }
  }
  return [COLUMNS, ...rows].join('\n');
}

export function exportOrderCsv(
  orders: Order[],
  filter?: { placedFrom?: string; placedTo?: string },
): string {
  const filtered =
    !filter || (!filter.placedFrom && !filter.placedTo)
      ? orders
      : orders.filter((o) => {
          return (
            (filter.placedFrom ? o.placedAt >= filter.placedFrom : true) &&
            (filter.placedTo ? o.placedAt <= filter.placedTo : true)
          );
        });
  return toCsv(filtered);
}
