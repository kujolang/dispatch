# Dispatch 1.4.2

- Verify compatibility with the official Kujo 1.11.0 release.
- Pin AI SDK 1.3.0 and Agents SDK 1.1.4. Enforce byte limits in UTF-8 and reject unverified replays in effect fixtures.

Use `release/dispatch-v1.4.2.refs` for reproducible installation. Quiesce old workers before upgrading; never mix lock protocols on a run directory. Existing 1.4 graph controls, resource accounting, approval receipts and recovery behavior are retained.

Effect assurance beta, participant interoperability alpha and the installed operator remain experimental and require a trusted local host. Separate participant SDK packages remain unpublished. Live provider and target-infrastructure certification remain deployment-specific.

The candidate and tagged release workflows require the full offline gate, companion integration checks, upgrade/restart/rollback rehearsals and clean installation checks before acceptance.
