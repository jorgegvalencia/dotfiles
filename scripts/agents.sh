#!/bin/bash
# Link provider-agnostic agent skills (agents/skills/*) into every AI provider.
#
# Source of truth: dotfiles/agents/skills/<skill>/SKILL.md (open Agent Skills format)
# Each skill is linked individually, so skills installed by other tools
# (e.g. `npx skills`, plugins) in the same folders are left untouched.
#
# To support a new provider, add its skills directory to SKILL_TARGETS.
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"
SKILLS_SRC="$DOTFILES_DIR/agents/skills"

SKILL_TARGETS=(
    "$HOME/.agents/skills"   # shared standard (Codex, OpenCode, Amp, ...)
    "$HOME/.claude/skills"   # Claude Code
    "$HOME/.gemini/skills"   # Gemini CLI
)

echo "Linking agent skills..."

for target_dir in "${SKILL_TARGETS[@]}"; do
    echo "  -> $target_dir"

    # Legacy layout: the whole directory was a symlink into the repo.
    if [[ -L "$target_dir" ]]; then
        rm "$target_dir"
    fi
    mkdir -p "$target_dir"

    # Drop dangling links to skills removed from the repo.
    for link in "$target_dir"/*; do
        if [[ -L "$link" && ! -e "$link" && "$(readlink "$link")" == "$SKILLS_SRC"/* ]]; then
            echo "     removed stale $(basename "$link")"
            rm "$link"
        fi
    done

    for skill in "$SKILLS_SRC"/*/; do
        name=$(basename "$skill")
        link="$target_dir/$name"

        if [[ -L "$link" ]]; then
            rm "$link"
        elif [[ -e "$link" ]]; then
            echo "     skip $name (existing non-symlink, managed elsewhere)"
            continue
        fi

        ln -s "${skill%/}" "$link"
        echo "     linked $name"
    done
done

# Third-party skills (listed in agents/third-party-skills.txt), installed with
# the skills CLI into ~/.agents/skills and linked into the agents below.
# Orca skills are intentionally not listed: Orca manages them itself.
THIRD_PARTY_LIST="$DOTFILES_DIR/agents/third-party-skills.txt"
SKILLS_AGENTS=(claude-code gemini-cli)

if [[ -f "$THIRD_PARTY_LIST" ]]; then
    if ! command -v npx &> /dev/null; then
        echo "npx not found: skipping third-party skills (install Node, then run 'make agents')"
    else
        echo "Installing third-party skills..."
        while read -r repo skills; do
            [[ -z "$repo" || "$repo" == \#* ]] && continue
            # shellcheck disable=SC2086
            npx --yes skills add "$repo" -g -y -a "${SKILLS_AGENTS[@]}" -s $skills
        done < "$THIRD_PARTY_LIST"
    fi
fi

echo "Agent skills linked!"
