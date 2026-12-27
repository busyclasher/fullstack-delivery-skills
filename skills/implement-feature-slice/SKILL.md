---
name: implement-feature-slice
description: Implement one bounded web feature or feature slice through the app's normal entry point and verify its acceptance criteria. Use when the requested behavior is ready to build or a larger feature has been sliced into deliverable changes.
---

# Implement a feature slice

1. Identify the requested behavior and its acceptance criteria. If there is no written spec, derive the smallest complete outcome from the request. Follow local project instructions and trace the relevant route, component, service, and storage only as far as the change reaches.
2. Reuse the closest existing flow for state, validation, permissions, and error handling. If the slice changes a shared contract, inspect its existing callers and older data before editing. Keep compatible behavior unless the request changes it.
3. Implement the path from the actual entry point to the intended outcome. Cover the relevant failure states and, when applicable, verify what happens on retry or reload. Keep adjacent cleanup and later slices outside the patch unless required for correctness.
4. Exercise the changed behavior through the normal entry point when the environment supports it. Run applicable project checks and add focused regression coverage when requested, required by the project, or needed to catch a specific gap. For a failed check, identify what the evidence supports about its relationship to the change.

Report the implemented behavior, the checks and their results, and anything you could not verify. If a check depends on inaccessible services or data, name that dependency so the result can be reproduced later.
