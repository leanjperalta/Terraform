---
name: authentication
description: How Terraform authenticates to OCI, and what must never be committed
---

- Local/dev work authenticates via the standard OCI CLI config file
  (`~/.oci/config`, API key + fingerprint + tenancy/region OCIDs), referenced by
  the Terraform OCI provider's `config_file_profile`.
- Do not hardcode tenancy OCID, user OCID, fingerprint, private key paths, or any
  secret directly in `.tf` files. These belong in `*.tfvars` files (gitignored) or
  environment variables — never committed.
- If/when this project adds CI/CD, authentication should move to a
  short-lived/federated mechanism (OCI Resource Principal, Instance Principal, or
  OIDC federation) instead of static API keys. Flag this as a to-do, don't block
  on it.
