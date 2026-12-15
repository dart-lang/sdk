---
name: release-analyzer
description: >-
  Prepare a release or start a new minor or major dev version for the analyzer
  and related packages (`_fe_analyzer_shared`, `analyzer`, `analyzer_plugin`,
  `analyzer_testing`, `analysis_server_plugin`). Use when asked to prepare an
  analyzer release or bump analyzer packages to a new minor or major version.
---

# Release Analyzer Packages

Manage releases and dev version bumps for `analyzer` and its synchronized
packages using `pkg/analyzer/doc/implementation/releasing.md` as the single
source of truth.

## Supported Workflows

| Mode | Trigger examples | Section in `pkg/analyzer/doc/implementation/releasing.md` |
| --- | --- | --- |
| `prepare-publish-cl` | `/release-analyzer prepare-publish-cl`, "prepare publish CL" | **Workflow: Prepare a release** |
| `start-minor-dev` | `/release-analyzer start-minor-dev`, "start new analyzer minor dev version" | **Workflow: Start a new minor version** |
| `start-major-dev` | `/release-analyzer start-major-dev`, "start new analyzer major dev version" | **Workflow: Start a new major version** |

## Steps

1. **Select the workflow**:
   - If the user's message unambiguously identifies one of `prepare-publish-cl`,
     `start-minor-dev`, or `start-major-dev`, proceed with that workflow.
   - If no mode is given, or the request is ambiguous (for example, bare `minor`
     or `major` without specifying whether to start a new `-dev` version or
     prepare a publish CL), ask the user to pick one of the three workflows
     (using an interactive multiple-choice prompt when available, otherwise a
     numbered list) and wait for their reply before editing any files.

2. **Read the release guide**:
   - Read `pkg/analyzer/doc/implementation/releasing.md` in full to confirm the
     current package list, cross-package dependency constraint policies, and
     the steps in the selected workflow section.

3. **Execute the workflow**:
   - Follow every step in the selected section of
     `pkg/analyzer/doc/implementation/releasing.md`.
   - Inspect the example commit or CL referenced at the end of that section
     before drafting the commit message.

4. **Verify**:
   - Review `git diff` across all modified `pubspec.yaml` and `CHANGELOG.md`
     files to confirm every version bump, dependency constraint, and changelog
     heading is consistent with `releasing.md`.
   - Present a concise summary of the edits and the prepared commit message.
