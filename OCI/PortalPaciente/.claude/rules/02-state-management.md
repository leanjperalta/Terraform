---
name: state-management
description: Terraform state handling rules — local state, no remote backend yet
---

State is **local** for now (no remote backend). This means:

- `terraform.tfstate` and `terraform.tfstate.backup` contain resource details
  (potentially including sensitive attribute values) in plaintext — never
  commit them to git. Confirm `.gitignore` excludes `*.tfstate*`, `.terraform/`,
  `*.tfplan`, and `*.tfvars` (except `*.tfvars.example`).
- Before any destructive-looking plan (resource replacement/deletion), call
  this out explicitly to the user — there's no remote backend locking or
  versioning safety net.
- If the user later asks to move to Object Storage remote state, treat that as
  a deliberate migration task, not something to do silently.
