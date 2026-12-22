# Architecture decision records

One file per decision, numbered, never edited after acceptance — a superseded
decision gets a new ADR that references the old one.

## Template

```markdown
# ADR NNNN — <title>

- **Status:** Accepted
- **Date:** YYYY-MM-DD
- **Lab:** Lab NN

## Context

What was true at the time. The forces, the constraints, the thing that made a
decision necessary.

## Decision

What was decided, stated in the active voice.

## Consequences

What this makes easy, what it makes hard, and what you now have to remember.

## Alternatives considered

What else was on the table, and why it was not chosen.
```

## Index

| ADR | Title | Status | Date |
| --- | ----- | ------ | ---- |

<!-- produced-by: Lab 00 — setup -->

| [ADR-0001](ADR-0001-export-status-transport.md) | Export status transport | Accepted | 2026-12-22 |

We will use Server-Sent Events (SSE) to stream export status updates to the
client until the export completes.

## Consequences

Clients get updates in near real time without polling load on the server.
The server must keep a long-lived connection per export and clean up on
disconnect. Clients must handle reconnects and missed events.

## Alternatives considered

Polling a status endpoint: simpler to implement and cache, but generates
repeated requests and adds latency. WebSockets were rejected as heavier than
needed for one-way status updates.

<!-- produced-by: Lab 02 — triage-and-discuss -->

| [ADR-0001](ADR-0001-export-status-transport.md) | Export status transport | Accepted | 2026-12-22 |
