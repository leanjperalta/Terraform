---
name: code-conventions
description: Module layout, naming, and versioning conventions for this repo
---

- Organize as reusable modules (`modules/network`, `modules/database`,
  `modules/storage`, `modules/iam`, `modules/compute`) called from
  per-environment root configs (`envs/dev`, `envs/prod`) or, for centrally
  owned resources, a shared root config (e.g. `envs/network` — see
  [[environment-isolation]]), each with its own `.tfvars` and compartment
  OCID.
- Naming follows a landing-zone style:
  `<resource-type>-<scope>-<purpose>-<env>-<seq>`, e.g. `vcn-shr-net-dev-01`,
  `vcn-shr-net-prd-01`. Tokens:
  - `resource-type`: short abbreviation (`vcn`, `sub`, `nsg`, `rt`, `igw`,
    `nat`, `lb`, `inst`, `db`, `bkt`, `pol`, `dg`, ...).
  - `scope`: `shr` for resources owned centrally in a shared compartment
    (e.g. `cmp-shr-network`); otherwise a project/env-specific token for
    resources that live inside a per-env compartment.
  - `purpose`: short domain descriptor (`net`, `app`, `db`, ...).
  - `env`: environment code (`dev`, `stg`, `prd`).
  - `seq`: 2-digit sequence (`01`, `02`, ...) distinguishing multiple
    instances of the same resource/env combination.
- Subnets (and other resources scoped to a specific workload/project rather
  than the shared network layer) use a variant that swaps `scope` for a
  project code and adds a region code: `<resource-type>-<env>-<project>-
  <region>-<purpose>-<seq>`, e.g. `snet-prd-ppac-gru-lb-01` (subnet, prod,
  project "ppac" = PortalPaciente, region code "gru" = sa-saopaulo-1, lb
  tier, seq 01). Use this form for anything identifiable with a specific
  workload; use the `scope`-based form above for VCN/IGW/NAT/route-table
  level objects that aren't tied to one workload.
- A resource whose job is to describe a relationship (e.g. a DRG attachment)
  may instead use a plain descriptive name, e.g. `attach-vcn-prd-to-drg` —
  prefer the structured forms above when the resource fits one.
- Pin provider version constraints (`required_providers` block); don't let the
  OCI provider float on an unconstrained version.
- No secrets, private keys, or connection strings in `.tf`/`.tfvars` committed to
  git. Use variables with no default, sourced from untracked `*.tfvars` or
  environment variables.
