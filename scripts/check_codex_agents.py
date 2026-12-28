"""Check project-scoped Codex roles and the skills that refer to them."""

from pathlib import Path
import re
import tomllib


def main():
    root = Path(__file__).resolve().parents[1]
    agent_paths = sorted((root / ".codex/agents").glob("*.toml"))
    if not agent_paths:
        raise SystemExit("No Codex agent definitions found in .codex/agents")

    roles = set()
    errors = []
    for path in agent_paths:
        try:
            with path.open("rb") as source:
                agent = tomllib.load(source)
        except (tomllib.TOMLDecodeError, UnicodeDecodeError) as error:
            errors.append(f"{path.relative_to(root)}: {error}")
            continue

        for key in ("name", "description", "developer_instructions"):
            value = agent.get(key)
            if not isinstance(value, str) or not value.strip():
                errors.append(f"{path.relative_to(root)}: {key} must be a nonempty string")
        if agent.get("name") != path.stem:
            errors.append(f"{path.relative_to(root)}: name must match the filename stem")
        else:
            roles.add(path.stem)

    for path in sorted((root / "skills").glob("*/SKILL.md")):
        referenced_roles = set(re.findall(r"`(delivery_[a-z0-9_]+)`", path.read_text(encoding="utf-8")))
        for name in sorted(referenced_roles - roles):
            errors.append(f"{path.relative_to(root)}: unknown Codex role {name}")

    if errors:
        raise SystemExit("\n".join(errors))
    print(f"Validated {len(roles)} Codex role definitions and their skill references.")


if __name__ == "__main__":
    main()
