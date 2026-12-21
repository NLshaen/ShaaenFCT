"""Sync an existing CurseForge file changelog without re-uploading its ZIP.

The original CurseForge_<tag>.json release asset remains the permanent upload
marker. Separate content-addressed markers record the most recent notes sync.
"""
import hashlib
import json
from pathlib import Path
import re
import subprocess

REPO = "NLshaen/ShaaenFCT"


def normalize_changelog(body):
    """Remove GitHub-only HTML comments; preserve visible Markdown notes."""
    visible = re.sub(r"<!--.*?-->", "", body or "", flags=re.S)
    return re.sub(r"\n{3,}", "\n\n", visible).strip()


def changelog_marker_name(tag, changelog):
    digest = hashlib.sha256(changelog.encode("utf-8")).hexdigest()
    return f"CurseForge_Changelog_{tag}_{digest[:16]}.json"


def latest_changelog_marker(release, tag):
    prefix = f"CurseForge_Changelog_{tag}_"
    matching = [a for a in release.get("assets", [])
                if a.get("name", "").startswith(prefix) and
                a.get("name", "").endswith(".json")]
    return max(matching, key=lambda a: (a.get("created_at") or "", a.get("id") or 0), default=None)


def record_changelog_sync(tag, project_id, file_id, changelog, directory, gh):
    """Only the auxiliary marker may be clobbered; never overwrite upload marker."""
    name = changelog_marker_name(tag, changelog)
    path = Path(directory) / name
    path.write_text(json.dumps({
        "tag": tag,
        "curseforgeProjectId": int(project_id),
        "curseforgeFileId": file_id,
        "changelogSha256": hashlib.sha256(changelog.encode("utf-8")).hexdigest(),
    }, indent=2) + "\n", encoding="utf-8")
    gh("release", "upload", tag, str(path), "--repo", REPO, "--clobber")


def sync_existing_changelog(release, tag, project_id, token, changelog, directory, gh):
    """Update an already-uploaded CurseForge file iff its notes changed."""
    wanted = changelog_marker_name(tag, changelog)
    latest = latest_changelog_marker(release, tag)
    if latest and latest.get("name") == wanted:
        print(f"CurseForge changelog already current for {tag}; no update needed.")
        return False

    original_name = f"CurseForge_{tag}.json"
    gh("release", "download", tag, "--repo", REPO,
       "--pattern", original_name, "--dir", str(directory))
    original = json.loads((Path(directory) / original_name).read_text(encoding="utf-8"))
    file_id = original.get("curseforgeFileId")
    if (original.get("tag") != tag or
            original.get("curseforgeProjectId") != int(project_id) or
            not isinstance(file_id, int) or file_id <= 0):
        raise ValueError("Invalid CurseForge upload marker: refusing to guess the file ID")

    metadata = {"fileID": file_id, "changelog": changelog, "changelogType": "markdown"}
    response = subprocess.run([
        "curl", "--silent", "--show-error", "--fail-with-body",
        "--request", "POST", "--max-time", "180",
        "--header", f"X-Api-Token: {token}",
        "--form-string", "metadata=" + json.dumps(metadata, ensure_ascii=False),
        f"https://wow.curseforge.com/api/projects/{project_id}/update-file",
    ], text=True, capture_output=True)
    if response.returncode != 0:
        raise RuntimeError("CurseForge changelog sync failed: " + response.stdout[:500])
    try:
        result = json.loads(response.stdout)
    except json.JSONDecodeError as exc:
        raise RuntimeError("CurseForge update-file response is not valid JSON") from exc
    if result.get("id") != file_id:
        raise RuntimeError("CurseForge update-file returned an unexpected file ID")

    record_changelog_sync(tag, project_id, file_id, changelog, directory, gh)
    print(f"Updated CurseForge changelog for {tag}, file {file_id} (ZIP unchanged).")
    return True
