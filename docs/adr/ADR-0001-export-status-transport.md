# ADR 0001 — Export status transport

- **Status:** Accepted
- **Date:** 2026-12-22
- **Lab:** Lab 02

## Context

Large order exports take minutes to produce. The client needs a way to learn
when an export is ready without holding one synchronous request open, and the
team had not agreed on whether status should be pushed or polled.

## Decision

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
