---
name: environment-isolation
description: How dev/staging/prod are isolated via OCI compartments
---

Environments (dev/prod, and staging if added later) are isolated **by OCI
compartment**, not by workspace or shared state file. Each environment gets:

- Its own compartment (and sub-compartments if a logical split helps, e.g.
  network vs. data vs. compute).
- Its own `*.tfvars` with that compartment's OCID and environment-specific
  sizing.
- No cross-environment resource references by hardcoded OCID — pass
  compartment/VCN/etc. OCIDs as variables.

Never let a `prod` compartment be the default/fallback value for a variable.
Require it to be explicitly supplied.

This project's compartment hierarchy: tenancy root → `cmp-lz` (landing zone) →
`cmp-dev` / `cmp-prod`. Dev and prod resources are scoped to their respective
child compartment, never to `cmp-lz` or the tenancy root directly.

## Centrally managed / shared resources

Some resources are intentionally **not** nested inside `cmp-dev`/`cmp-prod` —
they're owned centrally in a shared compartment that sits parallel to the
per-env compartments under `cmp-lz` (a hub-spoke / landing-zone pattern).
Example: networking lives in `cmp-shr-network` (tenancy root → `cmp-lz` →
`cmp-shr-network`), holding VCNs for both dev and prod even though compute,
database, and storage for those same environments live in `cmp-dev`/`cmp-prod`.

For these shared resources:
- The Terraform root config lives under its own `envs/<shared-name>` folder
  (e.g. `envs/network`), not under `envs/dev`/`envs/prod` — because the
  compartment, not the env folder, is what enforces isolation here.
- A single root config may create resources tagged for multiple environments
  (e.g. one `envs/network` run creating both the dev and prod VCN), as long as
  each resource carries an accurate `environment` tag (see
  [[security-compliance]]) so ownership stays auditable per env even though
  the compartment is shared.
