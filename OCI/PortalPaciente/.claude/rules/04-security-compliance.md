---
name: security-compliance
description: Mandatory security baseline — this system handles patient data
---

Treat every resource as potentially touching PHI-equivalent data unless proven
otherwise. Default to the stricter option when in doubt, and call out in review
when a looser option was chosen and why.

## Networking

- No public subnets for anything other than a load balancer / bastion tier.
  Compute, database, and application tiers live in private subnets with routing
  via NAT Gateway / Service Gateway.
- Security Lists / Network Security Groups: default-deny, explicit allow rules
  only, scoped to the smallest CIDR/port range that works. No `0.0.0.0/0` ingress
  except on a public load balancer's 443.
- Prefer NSGs over Security Lists for new resources (resource-level, easier to
  audit per-tier).

## Database

- Encryption at rest enabled (OCI-managed or customer-managed KMS key — prefer
  customer-managed for patient data so key rotation/revocation is explicit).
- No database endpoint with a public IP / public access. Access only via private
  endpoint from the application tier's subnet.
- Automated backups enabled with a retention period appropriate for compliance
  needs (ask if unspecified — don't assume a short default is fine for patient
  records).
- Audit logging enabled on the database where the service supports it.
- Applies to both the managed PostgreSQL service and Redis (Cache with Redis) —
  Redis instances holding session/patient-adjacent data stay in private subnets
  with no public endpoint, same as the database tier.

## Storage (Object/Block/File)

- Buckets default to **private** visibility; a bucket must never be made public
  without an explicit, reviewed reason (e.g. static public assets, not patient
  data).
- Encryption at rest enabled (customer-managed KMS key for anything holding
  patient data or backups of it).
- Enable versioning on buckets holding patient-related data or backups, to guard
  against accidental overwrite/delete.

## IAM / Identity

- Least privilege: policies scope to the specific compartment and the specific
  verb/resource-type needed (`inspect`/`read`/`use`/`manage` — don't default to
  `manage` when `use` suffices).
- No policy written at the tenancy root when a compartment-scoped policy
  achieves the same goal.
- Use Dynamic Groups (matching instance/resource rules) instead of embedding
  long-lived user credentials into compute instances or OKE workloads.
- Every policy statement's purpose should be inferable from its compartment
  scope and verbs — avoid broad wildcard policies "to save time."

## Compute

- No instance with a public IP unless it's a bastion or public-facing load
  balancer/ingress — application and worker nodes stay private.
- Enable OS Management / patching where available rather than leaving images
  unmanaged.

## Tagging

Every resource gets at minimum: `environment` (dev/prod),
`project=portalpaciente`, and `owner`. Add `data-classification` (e.g.
`phi`/`internal`/`public`) on anything storing or transiting patient data —
this makes it easy to audit what needs the strict rules above.
