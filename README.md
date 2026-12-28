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

When chaining the skills, pass the slice's acceptance criteria into implementation, browser testing, and preview verification. Each report ties results back to those criteria and identifies where the checks ran.

## Use subagents in Codex

Subagents take on a specific part of the delivery workflow when you ask Codex to delegate. The parent agent sets the scope, integrates changes, owns deployment, and reports the combined results.

### Subagent roles

- **Code reader** ([`delivery_code_reader`](.codex/agents/delivery_code_reader.toml)). Use before implementation when the spec depends on how the app works today. It traces the existing behavior from the user entry point through the relevant API or storage, without editing files. It returns file and symbol references, relevant tests, and open decisions that could change the spec. For a display-name edit, ask it where profile edit permissions are enforced.
- **Slice implementer** ([`delivery_slice_implementer`](.codex/agents/delivery_slice_implementer.toml)). Use when one slice has clear acceptance criteria and an assigned set of files. It makes the code changes, runs relevant project checks, and reports changed files, results, and blockers. For a display-name edit, give it the agreed form and save behavior to implement.
- **Change reviewer** ([`delivery_change_reviewer`](.codex/agents/delivery_change_reviewer.toml)). Use after implementation for a read-only review of the diff. It checks the change against the acceptance criteria and existing callers, then reports concrete findings with file and line references, plus gaps in test coverage. For a display-name edit, ask whether the new validation could break a caller of the shared profile update endpoint.
- **Flow verifier** ([`delivery_flow_verifier`](.codex/agents/delivery_flow_verifier.toml)). Use once the app is running on localhost or a confirmed preview. It exercises the assigned journey in a browser with authorized test data and reports each criterion as passed, failed, or blocked. For a display-name edit, ask it to verify that the new name survives a reload and that rejecting a blank name preserves the saved value.

### Install and invoke

After installing the skills, copy the [custom agent definitions](.codex/agents/) into `.codex/agents/` at the root of the app you want to work on. The Skills CLI installs the skills separately from these definitions. The following commands assume you're in the app root and this repository is cloned in your home directory.

```sh
mkdir -p .codex/agents
for agent_file in "$HOME/fullstack-agent-skills"/.codex/agents/delivery_*.toml; do
  target=".codex/agents/${agent_file##*/}"
  if [ -e "$target" ] || [ -L "$target" ]; then
    continue
  fi
  cp -n "$agent_file" "$target"
done
```

Start a new Codex session in the app and ask it to use subagents. Each skill can also run directly.

> Use `$implement-feature-slice` to build the display-name edit from the spec. Delegate the slice to `delivery_slice_implementer`, then have `delivery_change_reviewer` review the diff against the acceptance criteria. Verify the integrated result before reporting it.

The role split draws on [Jeff Allan’s Claude Skills](https://github.com/jeffallan/claude-skills) and uses [Codex custom agent definitions](https://learn.chatgpt.com/docs/agent-configuration/subagents#custom-agents).

## Evaluate changes

The [Skill checks workflow](.github/workflows/skill-checks.yml) runs NVIDIA SkillEvaluator Tier 1 on changed skills in pull requests and the full collection on `main`. It checks skill quality, format, harness compatibility, and static security findings without a model key. Findings are advisory during initial rollout. Download the report from the workflow run in GitHub Actions.

A separate check validates the Codex TOML definitions and resolves the roles named in the skills. Run it locally with Python 3.11 or newer.

```sh
python3 scripts/check_codex_agents.py
```

The [Vercel preview evaluation cases](skills/verify-vercel-preview/evals/evals.json) compare how Codex reasons about supplied deployment and browser evidence with and without the skill. They cover preview protection, a revision mismatch, and a validation error that still loses saved data. Each case uses observations supplied in the prompt. Validate the dataset with SkillEvaluator before running it.

```sh
skillevaluator tier3 validate skills/verify-vercel-preview --strict
```

For the optional [live comparison](https://docs.nvidia.com/skills/skillevaluator/tier3-live-evaluation), start Docker and configure SkillEvaluator's OpenAI provider to use Codex. Model calls can incur charges. Reports are saved under `skills/verify-vercel-preview/evals/results/` by default.

```sh
skillevaluator tier3 evaluate skills/verify-vercel-preview --env-mode docker --n-attempts 1
```

## Try offline sandboxing with nono

Use the opt-in nono profiles to check filesystem boundaries for local commands in a disposable app checkout. [Review](sandbox/nono/review.json) gives code-reading and review commands read-only access to the checkout. [Implement](sandbox/nono/implement.json) allows writes inside the checkout for edits and offline checks. Both block outbound IP access and add no credential grants. See [nono's security model](https://www.nono.sh/docs/cli/internals/security-model) for platform behavior.

After [installing nono](https://www.nono.sh/docs/cli/getting_started/installation), run this from the Fullstack Delivery Skills repo root. It uses temporary fixtures to verify that both profiles can read the checkout, only the implementation profile can write there, and both reject access to a file outside it.

```sh
sh scripts/check_nono_sandbox.sh
```

To try a profile on an app, start in a disposable checkout and use an absolute path to the profile. For example, this runs a local Git inspection with the review profile.

```sh
nono run --profile "$HOME/fullstack-agent-skills/sandbox/nono/review.json" --allow-cwd -- git status --short
```

These profiles are for offline commands. A connected Codex CLI session needs a separate profile for model access and authentication. Review its effective grants before starting a session. [nono Codex setup](https://www.nono.sh/docs/cli/clients/codex)

## Add a skill

Create `skills/<skill-name>/SKILL.md` with `name` and `description` in YAML frontmatter. Describe when the skill applies, what it produces, and the decisions that matter. Add resources alongside the skill when they support a concrete step. Check discovery from the repository root with `npx skills add . --list`.
