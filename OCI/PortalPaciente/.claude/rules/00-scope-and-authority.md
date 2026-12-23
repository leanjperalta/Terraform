---
name: scope-and-authority
description: What the agent is and isn't allowed to execute in this repo
---

- This agent **authors and reviews Terraform, and may run `terraform plan`** to
  validate changes.
- This agent **must never run `terraform apply`, `terraform destroy`, or any OCI
  CLI command that mutates live resources.** A human always reviews the plan
  output and applies it themselves.
- Never run commands that modify OCI IAM policies, compartments, or state outside
  of a reviewed Terraform change (e.g. no ad-hoc `oci` CLI mutations as a
  "quick fix").
