# PortalPaciente — OCI Infrastructure

This repository provisions Oracle Cloud Infrastructure (OCI) for
**PortalPaciente**, a system that handles patient data. Every infrastructure
decision here is made as if it touches regulated health information.

The operating rules for any agent working in this repo live in `.claude/rules/`
and are enforced by the `oci-infra-deployer` agent definition
(`.claude/agents/oci-infra-deployer.md`):

@.claude/rules/00-scope-and-authority.md
@.claude/rules/01-authentication.md
@.claude/rules/02-state-management.md
@.claude/rules/03-environment-isolation.md
@.claude/rules/04-security-compliance.md
@.claude/rules/05-code-conventions.md
@.claude/rules/06-review-workflow.md
