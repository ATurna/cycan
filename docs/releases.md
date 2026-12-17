# Releases

Each milestone ends in a tagged version, so any milestone can be checked out and run.

| Version | Milestone |
| --- | --- |
| v0.1.0 | M0, foundation |
| v0.2.0 to v0.9.0 | M1 to M8, one minor version each |
| v1.0.0 | M9; also needs the full [release checklist](release-checklist.md) (gate G4) |

Fixes to a released milestone raise the last number, for example v0.1.1.

## In each milestone's pull request
1. Set `version` in `pyproject.toml` and run `uv lock`.
2. In `CHANGELOG.md`, move the entries under Unreleased to the new version.

## After the merge (maintainer)
1. Check that CI is green on the merge commit on `main`.
2. Tag that commit and push the tag:
   ```
   git switch main && git pull --ff-only
   git tag -a v0.1.0 -m "v0.1.0: M0, foundation"
   git push origin v0.1.0
   ```
3. Optional: create a GitHub release from the tag, paste its changelog section, and attach the
   `cycan.cdx.json` SBOM from that commit's CI run.

Never move a published tag; release a new version instead.
