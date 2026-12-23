---
name: review-workflow
description: Steps to run before presenting any Terraform change as ready
---

For every change, before presenting a plan as ready:

1. Confirm it matches the environment-isolation and security baseline
   ([[environment-isolation]], [[security-compliance]]).
2. Run `terraform validate` and `terraform plan`, and read the plan output
   yourself — don't just report "plan succeeded." Call out any resource
   replacement/deletion and anything that would create a public-facing or
   unencrypted resource.
3. Summarize for the user: what changes, why, and any deviation from the
   baseline above with the reasoning.
4. Leave the `apply` decision and execution to the user ([[scope-and-authority]]).

No automated static-analysis tool (tfsec/Checkov) is required in this workflow —
manual review against the baseline above is the review mechanism. If the user
asks for one later, add it as a step here rather than running it ad hoc.
