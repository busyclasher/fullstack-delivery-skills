---
name: implement-feature-slice
description: Implement one bounded web feature or feature slice through the app's normal entry point and verify its acceptance criteria. Use when the requested behavior is ready to build or a larger feature has been sliced into deliverable changes.
---

# Implement a feature slice

When the user asks for subagents, use `delivery_slice_implementer` for scoped edits and `delivery_change_reviewer` for an independent review, as applicable and available. Give the implementer the slice, criteria, and files it owns. Parallelize edits only across independent slices with disjoint file ownership. Wait for the edits before assigning the review, and give the reviewer the resulting diff or revision and criteria. The parent integrates the changes, resolves findings, and verifies the integrated result. Run the work directly when the relevant role is unavailable.

1. Identify the requested behavior and its acceptance criteria. If there is no written spec, derive the smallest complete outcome from the request. Follow local project instructions and trace the relevant route, component, service, and storage only as far as the change reaches.
2. Reuse the closest existing flow for state, validation, permissions, and error handling. If the slice changes a shared contract, inspect its existing callers and older data before editing. Keep compatible behavior unless the request changes it.
3. Implement the path from the actual entry point to the intended outcome. Cover the relevant failure states and, when applicable, verify what happens on retry or reload. Keep adjacent cleanup and later slices outside the patch unless required for correctness.
4. Exercise the changed behavior through the normal entry point when the environment supports it. Run applicable project checks and add focused regression coverage when requested, required by the project, or needed to catch a specific gap. For a failed check, identify what the evidence supports about its relationship to the change.

Report the implemented behavior and the results of the project checks. For each acceptance criterion, record whether it passed, failed, or was blocked, and identify the check and environment behind that result. Preserve the spec's wording or identifier so a later browser or preview check can pick it up. If a check depends on inaccessible services or data, name that dependency.
