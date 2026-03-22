#!/usr/bin/env python3
"""
Scaffold a new Power Platform solution workspace from the bundled template.
"""

from __future__ import annotations

import argparse
import re
import shutil
import stat
from pathlib import Path


TEXT_SUFFIXES = {
    ".env",
    ".example",
    ".gitignore",
    ".md",
    ".py",
    ".sh",
    ".txt",
    ".xml",
    ".yaml",
    ".yml",
}
PRESETS = {"assessment", "enterprise"}


def slugify(value: str) -> str:
    value = value.strip().lower()
    value = re.sub(r"[^a-z0-9]+", "-", value)
    value = re.sub(r"-{2,}", "-", value).strip("-")
    return value or "power-platform-project"


def pascal_case(value: str) -> str:
    parts = re.findall(r"[A-Za-z0-9]+", value)
    if not parts:
        return "PowerPlatformSolution"
    return "".join(part[:1].upper() + part[1:] for part in parts)


def publisher_prefix(value: str) -> str:
    cleaned = re.sub(r"[^a-z0-9]", "", value.lower())
    words = re.findall(r"[A-Za-z0-9]+", value)
    initials = "".join(word[0].lower() for word in words if word)
    if len(initials) >= 2:
        return initials[:6]
    if not cleaned:
        cleaned = "pp"
    if len(cleaned) < 2:
        cleaned = (cleaned + "pp")[:2]
    return cleaned[:6]


def default_canvas_app_name(project_name: str) -> str:
    lowered = project_name.strip().lower()
    if lowered.endswith(" app") or lowered.endswith(" application"):
        return project_name.strip()
    return f"{project_name.strip()} App"


def replace_tokens(text: str, mapping: dict[str, str]) -> str:
    for key, value in mapping.items():
        text = text.replace(key, value)
    return text


def is_text_template(path: Path) -> bool:
    if path.name == "Makefile":
        return True
    return any(path.name.endswith(suffix) for suffix in TEXT_SUFFIXES) or path.suffix in TEXT_SUFFIXES


def apply_template_tokens(root: Path, token_map: dict[str, str]) -> None:
    for path in sorted(root.rglob("*")):
        if path.is_dir():
            continue
        if is_text_template(path):
            text = path.read_text()
            path.write_text(replace_tokens(text, token_map))


def main() -> int:
    parser = argparse.ArgumentParser(description="Scaffold a new Power Platform solution workspace.")
    parser.add_argument("target_dir", help="Directory to create")
    parser.add_argument("--project-name", required=True, help="Human-friendly project name")
    parser.add_argument("--solution-unique-name", help="Dataverse solution unique name")
    parser.add_argument("--solution-friendly-name", help="Dataverse solution display name")
    parser.add_argument("--publisher-name", help="Publisher display name")
    parser.add_argument("--publisher-prefix", help="Publisher prefix")
    parser.add_argument("--canvas-app-name", help="Canvas app display name")
    parser.add_argument("--environment-url", default="", help="Target Dataverse environment URL")
    parser.add_argument("--preset", choices=sorted(PRESETS), default="enterprise", help="Scaffold preset")
    args = parser.parse_args()

    target_dir = Path(args.target_dir).expanduser().resolve()
    if target_dir.exists():
        raise SystemExit(f"Target directory already exists: {target_dir}")

    skill_dir = Path(__file__).resolve().parent.parent
    template_dir = skill_dir / "assets" / "project-template"
    preset_dir = skill_dir / "assets" / "project-presets" / args.preset
    if not template_dir.exists():
        raise SystemExit(f"Template directory not found: {template_dir}")
    if not preset_dir.exists():
        raise SystemExit(f"Preset directory not found: {preset_dir}")

    project_name = args.project_name.strip()
    project_slug = slugify(project_name)
    solution_unique_name = args.solution_unique_name or pascal_case(project_name)
    solution_friendly_name = args.solution_friendly_name or project_name
    publisher_name_value = args.publisher_name or f"{project_name} Publisher"
    publisher_prefix_value = args.publisher_prefix or publisher_prefix(project_name)
    canvas_app_name = args.canvas_app_name or default_canvas_app_name(project_name)
    canvas_app_file = f"{project_slug}.msapp"
    pac_auth_profile = solution_unique_name

    token_map = {
        "__PROJECT_NAME__": project_name,
        "__PROJECT_SLUG__": project_slug,
        "__PROJECT_PRESET__": args.preset,
        "__SOLUTION_UNIQUE_NAME__": solution_unique_name,
        "__SOLUTION_FRIENDLY_NAME__": solution_friendly_name,
        "__PUBLISHER_NAME__": publisher_name_value,
        "__PUBLISHER_PREFIX__": publisher_prefix_value,
        "__PAC_ENVIRONMENT_URL__": args.environment_url,
        "__PAC_AUTH_PROFILE__": pac_auth_profile,
        "__CANVAS_APP_NAME__": canvas_app_name,
        "__CANVAS_APP_FILE__": canvas_app_file,
        "__GENERATE_MANAGED_ZIP__": "true" if args.preset == "enterprise" else "false",
    }

    shutil.copytree(template_dir, target_dir)
    shutil.copytree(preset_dir, target_dir, dirs_exist_ok=True)
    apply_template_tokens(target_dir, token_map)

    example_env = target_dir / ".power-platform" / "project.env.example"
    actual_env = target_dir / ".power-platform" / "project.env"
    if example_env.exists():
        actual_env.write_text(example_env.read_text())

    for script_path in (target_dir / "scripts").glob("*.sh"):
        script_path.chmod(script_path.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
    for script_path in (target_dir / "scripts").glob("*.py"):
        script_path.chmod(script_path.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)

    print(f"Scaffold created: {target_dir}")
    print(f"Project name: {project_name}")
    print(f"Preset: {args.preset}")
    print(f"Solution unique name: {solution_unique_name}")
    print(f"Publisher prefix: {publisher_prefix_value}")
    print("Next steps:")
    print("  1. Review .power-platform/project.env")
    print("  2. Fill docs/requirements-map.md and preset-specific docs")
    print("  3. Add unpacked app and solution source")
    print("  4. Run scripts/preflight.sh")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
