---
name: verify-vercel-preview
description: Verify a web feature on an existing Vercel preview or create an authorized preview and check it against feature acceptance criteria. Use for Vercel preview smoke checks and pre-merge verification.
---

# Verify a Vercel preview

When the user asks for subagents and `delivery_flow_verifier` is available, confirm the preview and its revision or snapshot before handing off browser checks. Give the verifier the confirmed URL, assigned criteria, and authorized test setup. Keep deployment creation and retries in the main thread. Run the checks directly when delegation or browser access in the subagent is unavailable.

1. Determine the project and the revision or working snapshot under review. Use the project's deployment instructions, workspace configuration, and connected Vercel tools to identify the Vercel project. In a monorepo, confirm which app and project root the preview should represent. Resolve discrepancies before creating a deployment.
2. Use a preview supplied by the user or already available for the requested revision when appropriate. Create a deployment only when requested. Use the project's established Vercel workflow and confirm that it targets the preview environment. Use configured authentication for protected previews and keep credential values out of command arguments and reports.
3. Confirm the deployment is ready, is a preview, and matches the requested revision when that information is available. If the deploy fails, inspect the first actionable build error and only retry when the cause is understood and the retry is within scope. Treat unrelated infrastructure or configuration changes as separate work.
4. Open the relevant route and check the changed behavior against the feature's acceptance criteria. A successful build confirms that the build completed. An interactive check establishes whether the user flow works. If the feature writes data, exercise it only against appropriate test data with authorized access. Record the checks you could perform and flag gates such as preview protection or missing test accounts.

Return the preview URL when available and the deployed revision or snapshot if confirmed. Report each acceptance criterion as passed, failed, or blocked based on evidence from that preview. Use the spec's wording or identifier when available. Name the missing prerequisite for any blocked check.
