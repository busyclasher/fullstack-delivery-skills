---
name: test-web-flow
description: Exercise a specific user journey on a running web app and collect evidence for each acceptance criterion. Use for browser smoke tests, reproducing UI bugs, or checking a feature on localhost or an existing preview URL.
---

# Test a web flow

When the user asks for subagents and `delivery_flow_verifier` is available, give it the confirmed URL, assigned criteria, and authorized test setup. Keep app startup and shutdown in the main thread. Run dependent browser steps together and use separate test records for parallel journeys that write state. Run the checks directly when delegation or browser access in the subagent is unavailable.

1. Identify the route, target environment, and required starting state. Use the feature's acceptance criteria or derive observable expectations from the request. Pick the main journey and an error or retry path where the changed behavior makes one relevant.
2. Prefer the project's existing browser tests and fixtures. For an exploratory check, use the available browser tool or Playwright if the project already supports it. Reuse a running local server after confirming it serves the right app. If you start a server, use the project's documented command and stop only the process you started. On a shared preview, use authorized test access and records you can safely create or edit. Report any blocked step if that access is missing.
3. Inspect the rendered page to identify controls by role or label. Use stable test IDs where visible labels are ambiguous. Wait for the UI state the next action depends on, such as a loaded form or a completed save. For a change that claims persistence, reload or reopen the relevant view and verify the saved value. For a negative case, assert both the visible feedback and any state that must be preserved.
4. If a check fails, capture the smallest useful evidence. Record the action sequence and exact visible result. Include a screenshot, relevant console error, or failed request status only when it helps diagnose the failure. Keep credentials and personal data out of evidence. When a one-off script is useful, keep it temporary unless the user requests a permanent test or the project calls for regression coverage.

Report the URL or local route, the browser and conditions used when relevant, and each criterion as passed, failed, or blocked. Use the spec's wording or identifier when available. For failures, include expected behavior, observed behavior, and steps to reproduce. For blocked checks, record the missing prerequisite.

## Reference

The browser inspection and evidence collection approach draws on [Anthropic's Web Application Testing skill](https://github.com/anthropics/skills/tree/main/skills/webapp-testing), listed in [AgenticSkills](https://agenticskills.io/skills/webapp-testing).
