# Flaky test triage

How to diagnose a CI check that fails intermittently, using the
`discount.test.ts` flake as the worked example.

## Symptom

On the same commit, one matrix leg of CI failed while the other passed:

- `verify (24)` failed in `src/domain/discount.test.ts` with
  `AssertionError: expected +0 to be 30000`.
- `verify (25)` passed.

A check that produces different results for the same code is not a
"nuisance" to retry until it goes green — it is a bug in the test or in the
code under test.

## Cause

The test picked an order from the `shipment` array at random:

```ts
const sampled = shipment[Math.floor(Math.random() * shipment.length)];
expect(discountCents(sampled!.subtotalCents, 'BULK15')).toBe(30_000);
```

The shipment holds a large order (200,000 cents, discount 30,000) and a small
one (50,000 cents, discount 0). Whenever `Math.random()` selected the small
order, the assertion expected 30,000 and got 0, so the test failed roughly half
the time.

## Fix

Remove the randomness and assert both orders deterministically:

```ts
it('applies the bulk discount to a large order and none to a small one', () => {
  expect(discountCents(shipment[0]!.subtotalCents, 'BULK15')).toBe(30_000);
  expect(discountCents(shipment[1]!.subtotalCents, 'BULK15')).toBe(0);
});
```

Do not mask the failure with retries or by loosening the assertion — the
randomness itself was the defect.

## Detecting flakiness in future

- Compare the legs of the same run (Node 24 vs Node 25) — different outcomes
  on the same commit point at non-determinism.
- Re-run the same commit and compare conclusions:
  ```bash
  gh api "repos/<owner>/<repo>/actions/runs?head_sha=<sha>&per_page=30" \
    --jq '.workflow_runs[] | "\(.id) \(.name) \(.conclusion)"'
  ```
- Run the suspect test repeatedly locally:
  ```bash
  for i in 1 2 3 4 5; do pnpm vitest run src/domain/discount.test.ts || break; done
  ```

<!-- produced-by: Lab 06 — ci-gate -->
