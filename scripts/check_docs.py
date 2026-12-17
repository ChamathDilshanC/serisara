"""
Module: check_docs.py

Description:
    Validates relative links and heading anchors in every tracked Markdown file
    of this repository. External URLs are not fetched. Uses only the standard
    library so it runs without installing anything.

Author: ChamathDilshanC
Created: 2026-12-17
Last Modified: 2026-12-17
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Design inputs are kept byte for byte, so their links are not ours to fix.
EXCLUDED_PREFIXES = ("docs/source/",)
LINK = re.compile(r"(?<!!)\[[^\]]*\]\(([^)\s]+)\)")
HEADING = re.compile(r"^#{1,6}\s+(.*)$", re.MULTILINE)
FENCE = re.compile(r"^```.*?^```", re.MULTILINE | re.DOTALL)


def slugify(heading: str) -> str:
    """Return the anchor GitHub generates for a heading."""
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", heading).replace("`", "")
    text = re.sub(r"[^\w\- ]", "", text.strip().lower())
    return text.replace(" ", "-")


def tracked_markdown() -> list[Path]:
    """List Markdown files known to Git, including new unignored ones."""
    output = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "*.md"],
        cwd=ROOT,
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    names = sorted(set(output.split("\n")) - {""})
    return [ROOT / name for name in names if not name.startswith(EXCLUDED_PREFIXES)]


def check_file(path: Path) -> list[str]:
    """Return one message per broken relative link or anchor in a file."""
    text = FENCE.sub("", path.read_text(encoding="utf-8"))
    problems = []
    for target in LINK.findall(text):
        if re.match(r"[a-z]+:", target):
            continue
        file_part, _, anchor = target.partition("#")
        destination = (path.parent / file_part).resolve() if file_part else path
        label = f"{path.relative_to(ROOT).as_posix()}: {target}"
        if not destination.exists():
            problems.append(f"{label} (missing file)")
        elif anchor and destination.suffix == ".md":
            body = FENCE.sub("", destination.read_text(encoding="utf-8"))
            if anchor not in {slugify(title) for title in HEADING.findall(body)}:
                problems.append(f"{label} (missing anchor)")
    return problems


def main() -> int:
    """Check all files and return a process exit code."""
    files = tracked_markdown()
    problems = [problem for path in files for problem in check_file(path)]
    for problem in problems:
        print(problem)
    print(f"{len(files)} files checked, {len(problems)} broken links")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
