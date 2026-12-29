#!/bin/bash
# ---------------------------------------------------------------------------
# Open a pull request from this fork to Nayanika's repository.
#
#     bash open_pr.sh
#
# Nothing is pushed or created until you confirm at the prompt.
# ---------------------------------------------------------------------------
#
# HOW THIS REPOSITORY IS WIRED
#
#   origin    https://github.com/JordiVillaFreixa/LmrR_EVB   <- yours
#   upstream  git@github.com:ND7996/LmrR_EVB                 <- Nayanika's
#
# Your fork is a real GitHub fork of hers (same fork network), so a
# cross-repository pull request is possible. On her repository you have
# **read access only** -- no push -- so a PR is not merely the polite route,
# it is the only one. `gh` is authenticated as JordiVillaFreixa with the
# 'repo' scope, which is enough to open it.
#
# WHAT THE PULL REQUEST WOULD CONTAIN  (measured 29 Dec 2026)
#
#   4 commits, 0 behind upstream/main -- so it merges without a rebase.
#   9055 files changed, 2018 insertions, 1 244 371 deletions.
#
#   Those deletions are not a mistake. 1 244 136 of them are in charges/:
#   the 230 MB conda environment that had been committed, plus the ~27
#   notebooks and the zip files. The rest is small: a stray file literally
#   named "et --hard <commit_hash>" (a mistyped `git reset`), and edits to
#   stepwise/README.md and the root README.
#
#   What the PR adds: campaign/ (918 lines -- the protocol, the recovered MD
#   settings, the mapping findings), QM/ (573 -- the audit), env/ (130 --
#   the environment specs that replace the committed one), references/ (61),
#   concerted/README.md, and the rewritten root README.
#
# THREE THINGS TO KNOW BEFORE YOU SEND IT
#
#   1. She will open a PR that says "1.2 million lines deleted". Say in the
#      first line of the description that it is the committed environment and
#      the notebooks, or the number alone will alarm her. The body below does.
#
#   2. **This does not shrink the repository.** The blobs stay in history;
#      .git is still ~385 MB. Removing them for good needs a history rewrite
#      and a force-push, which is hers to agree to, not something a PR can do.
#      Raise it as a question in the PR, which is what the body does.
#
#   3. The PR goes out ready for review, not as a draft: opening it notifies
#      her straight away. The confirmation prompt is the last point at which
#      you can stop.
#
# ---------------------------------------------------------------------------

set -e
cd "$(dirname "$0")"

BRANCH=jvf/cleanup-and-campaign
UPSTREAM_REPO=ND7996/LmrR_EVB
BASE=main

# --- checks ----------------------------------------------------------------

if [ -n "$(git status --porcelain)" ]; then
    echo "The working tree has uncommitted changes. Commit them first:"
    git status --short
    exit 1
fi

git fetch upstream --quiet
BEHIND=$(git rev-list --count main..upstream/main)
AHEAD=$(git rev-list --count upstream/main..main)

echo "About to open a pull request:"
echo
echo "  from   JordiVillaFreixa/LmrR_EVB : $BRANCH   (a copy of your main)"
echo "  into   $UPSTREAM_REPO : $BASE"
echo
echo "  $AHEAD commits to propose, $BEHIND commits behind her main."
git log --oneline upstream/main..main | sed 's/^/    /'
echo
git diff --shortstat upstream/main...main | sed 's/^/  /'
echo

# This script is a local helper: its header is written for you, not for her,
# and it has no business in her repository. The branch is made from main, so
# check main, which exists whether or not the branch does yet.
if git diff --name-only "upstream/$BASE...main" | grep -qx open_pr.sh; then
    echo "  NOTE: this branch carries open_pr.sh into her repository."
    echo "        Point the branch at the commit before you added it, e.g."
    echo "            git branch -f $BRANCH <commit>"
    echo "            git push --force-with-lease origin $BRANCH"
    echo
fi

if [ "$BEHIND" -gt 0 ]; then
    echo "  WARNING: she has moved on since you forked. Rebase before sending:"
    echo "      git rebase upstream/main"
    echo
fi

echo "  This is not a draft: opening it notifies her for review straight away."
echo
read -r -p "Open it? [y/N] " reply
[ "$reply" = "y" ] || { echo "Nothing done."; exit 0; }

# --- do it -----------------------------------------------------------------

# The commits already sit on main. Give them a branch of their own so that
# the PR has a stable head and your main stays free to move.
git branch -f "$BRANCH" main
git push -u origin "$BRANCH"

gh pr create \
  --repo "$UPSTREAM_REPO" \
  --base "$BASE" \
  --head "JordiVillaFreixa:$BRANCH" \
  --title "Remove the committed environment, add the EVB campaign protocol" \
  --body "$(cat <<'EOF'
**The deletion count is the committed conda environment, not your work.**
Of the ~1.24 M deleted lines, 1 244 136 are in `charges/`: the 230 MB
materialised conda environment that had been committed, the ~27 exploratory
notebooks, and the zip files. Everything else deleted is a stray file named
`et --hard <commit_hash>`, created by a mistyped `git reset`.

### What this adds

- **`campaign/`** — the protocol for producing the barriers the paper needs:
  three numbered scripts, the recovered MD settings (`MD_SETTINGS.md`) and
  what the residue mapping turned out to be (`MAPPING_FINDINGS.md`).
- **`env/`** — conda / venv / Docker specs, so the environment is declared
  rather than committed.
- **`QM/audit/`** — an audit of the QM work as it currently stands.
- **`references/`** — all the PDFs in one place.
- A `README.md` in every directory saying what is there and how to run it.

### The one finding that changes a number in the paper

The residue mapping, re-derived from the coordinates of all 18 mutant
structures: `LEU17A` is **L18A** and `ASN18A` is **N19A**. The mapping in
`concerted/analysis/dotplot.py` put a leucine onto an asparagine. Correcting
it moves the headline correlation from Pearson −0.320 to **−0.408**
(Spearman −0.247 to **−0.386**). `ASN19A` turns out to be a label with no
structure and no residue behind it.

`dotplot.py` is left unpatched on purpose, with a header explaining why: it is
the record of where the published numbers came from. The canonical mapping is
`campaign/mapping.csv`.

### A question only you can answer

This PR does **not** shrink the repository: the environment blobs stay in the
history and `.git` is still ~385 MB. Clearing them needs a history rewrite and
a force-push. The repository is yours and you have collaborators, so I have
not touched history. Do you want me to, and if so, when?

The other open questions — above all where the cluster output under
`/home/hp/results/LMRR` lives — are in the working appendix of the manuscript
PDF, built with `make draft` in the paper repository.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)" || {
    # The usual reason this fails: a pull request for this branch already
    # exists. That is not a problem -- the push above has already added the
    # new commits to it. GitHub allows only one open PR per branch pair.
    EXISTING=$(gh pr list --repo "$UPSTREAM_REPO" --head "$BRANCH" \
                 --json url,isDraft --jq '.[0] | "\(.url) draft=\(.isDraft)"')
    echo
    echo "No new pull request was created. One already exists, and your push"
    echo "has just updated it:"
    echo "    $EXISTING"
    echo
    echo "If it says draft=true, it is not in front of her yet. Mark it ready:"
    echo "    gh pr ready --repo $UPSTREAM_REPO <number>"
    exit 0
}

echo
echo "Opened, and she is notified. The URL is above."
