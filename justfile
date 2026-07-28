default:
    @just --list --unsorted

build:
    swift build

test:
    swift test --parallel --filter Unit

perf:
    swift test --filter Performance -Xswiftc -O

format:
    swift format --in-place --parallel --recursive Package.swift Sources Tests

lint:
    swift format lint --strict --parallel --recursive Package.swift Sources Tests

check: lint test perf

clean:
    swift package clean

# cut a release: stamp CHANGELOG, run checks, commit, tag, push, publish a GitHub release
release version:
    #!/usr/bin/env bash
    set -euo pipefail
    version={{ quote(version) }}

    [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "version must be X.Y.Z, got: $version" >&2; exit 1; }
    [[ "$(git branch --show-current)" == "main" ]] || { echo "releases are cut from main" >&2; exit 1; }
    [[ -z "$(git status --porcelain)" ]] || { echo "working tree is not clean" >&2; exit 1; }
    git fetch origin main --tags
    [[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "main is not in sync with origin/main" >&2; exit 1; }
    ! git rev-parse -q --verify "refs/tags/$version" >/dev/null || { echo "tag $version already exists" >&2; exit 1; }

    grep -q '^## unreleased$' CHANGELOG.md || { echo "CHANGELOG.md has no '## unreleased' section" >&2; exit 1; }
    notes="$(awk '/^## unreleased$/ { found = 1; next } /^## / { exit } found' CHANGELOG.md)"
    [[ -n "$(tr -d '[:space:]' <<< "$notes")" ]] || { echo "the unreleased section is empty" >&2; exit 1; }

    just check

    sed -i '' "s/^## unreleased$/## $version — $(date +%Y-%m-%d)/" CHANGELOG.md
    git commit -am "Release $version"
    git tag "$version"
    git push origin main "$version"
    gh release create "$version" --title "$version" --notes "$notes"
