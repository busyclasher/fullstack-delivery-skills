# Fullstack Delivery Skills

A small collection of agent skills for taking a web feature from a request to a verified change and, when needed, a Vercel preview. Each skill can run on its own and uses the target project's conventions and commands.

| Skill | Use it when | You get |
| --- | --- | --- |
| [specify-web-feature](skills/specify-web-feature/SKILL.md) | A feature request leaves product behavior or delivery scope open | A repo-aware spec with acceptance criteria and implementation slices |
| [implement-feature-slice](skills/implement-feature-slice/SKILL.md) | A feature or one of its slices is ready to build | A working change through the normal app entry point, with verification evidence |
| [test-web-flow](skills/test-web-flow/SKILL.md) | You need to verify a user journey in a browser | Results for each acceptance criterion, with evidence and reproduction steps for failures |
| [verify-vercel-preview](skills/verify-vercel-preview/SKILL.md) | You need to verify a change on a Vercel preview | A confirmed preview URL, or a clear account of what prevented verification |

## Try the skills locally

From the root of the app where you want to use the skills, point the Skills CLI at your local clone of this repository. The command below assumes the clone is in your home directory.

```sh
npx skills add "$HOME/fullstack-agent-skills" --agent codex --yes
```

Once the repository is on GitHub, pass the repository and `--skill` to install an individual skill. Use the actual repository name if it differs from the one below.

```sh
npx skills add busyclasher/fullstack-delivery-skills --skill specify-web-feature --agent codex --yes
```

## Example workflow

1. “Use `$specify-web-feature` to plan profile editing in this app. Users should be able to change their display name.”
2. “Use `$implement-feature-slice` to build the display-name edit from that plan.”
3. “Use `$test-web-flow` on localhost to check that a display-name change survives a reload and that a blank name is rejected without overwriting the saved name.”
4. “Use `$verify-vercel-preview` to deploy a preview and repeat the profile checks. Use existing test access if available.”

## Add a skill

Create `skills/<skill-name>/SKILL.md` with `name` and `description` in YAML frontmatter. Describe when the skill applies, what it produces, and the decisions that matter. Add resources alongside the skill when they support a concrete step. Check discovery from the repository root with `npx skills add . --list`.
