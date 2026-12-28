---
name: specify-web-feature
description: Turn a web feature request into an implementation-ready spec by mapping existing app behavior, resolving consequential choices, and defining observable acceptance criteria. Use for planning a new or changed user-facing feature before implementation.
---

# Specify a web feature

When the user asks for subagents and `delivery_code_reader` is available, delegate a focused repository question, such as where the existing flow enforces edit permissions. Give it the requested behavior and a starting route or file when known. Use its evidence to write the spec and resolve any consequential decisions in the main thread. Otherwise, inspect the flow directly.

1. Read the project's instructions and trace the closest existing workflow from the user entry point. Inspect affected routes, shared components, and contracts where relevant. Use what you find to ground the spec and retain the app's conventions.
2. Describe who needs the feature, the task they are trying to complete, and the visible outcome. Identify what the request leaves open. Ask only about decisions that materially change the outcome, such as who can edit a shared resource. Carry reversible details forward as named assumptions.
3. Specify the user journey and relevant states such as empty results, denied access, failed saves, or retry. Describe API, data, or compatibility changes only where the feature crosses those boundaries. Distinguish observed behavior from proposed behavior.
4. Turn the important behavior into acceptance criteria. For each criterion, give the starting state, user action, and observable result. Include a failure path if it could leave the user with misleading feedback or inconsistent state.
5. If the feature needs several changes, propose slices that can each be demonstrated through a normal entry point. Identify dependencies that affect their order and include a short verification plan.

Return the spec in the conversation unless the user asks for a file or the project has an established location for specs. Include the intended outcome, behavior, acceptance criteria, and any decisions still open. Keep the level of detail proportional to the feature.
