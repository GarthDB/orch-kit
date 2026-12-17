#!/usr/bin/env python3
# Copyright 2026 Adobe. All rights reserved.
"""watch-authors: start a Sonnet reviewer for every finished (idle) author whose PR is open and
has never had a reviewer. No model call: shell, gh and paseo only. Never messages the orchestrator;
appends to ~/orch-kit/reports/watch-authors.log. Dry run unless --apply. Round 2+ stays manual.
Stops itself after 2026-12-18 18:00 local (credit break)."""
import json, os, re, subprocess, sys, time, datetime
HOME = os.path.expanduser("~")
REPO = os.environ.get("SDD_ORCH_REPO", f"{HOME}/.paseo/worktrees/059m7b51/orchestrator-session-27")
LOG = f"{HOME}/orch-kit/reports/watch-authors.log"
APPLY = "--apply" in sys.argv
SONNET = "opencode/github-copilot/claude-sonnet-5.5"
STOP = datetime.datetime(2026, 12, 18, 18, 0)

def log(msg):
    line = f"{datetime.datetime.now():%F %T} {'APPLY' if APPLY else 'DRY'} {msg}"
    print(line)
    os.makedirs(os.path.dirname(LOG), exist_ok=True)
    with open(LOG, "a") as f: f.write(line + "\n")

def sh(cmd, env=None, timeout=120):
    r = subprocess.run(cmd, capture_output=True, text=True, env=env, timeout=timeout)
    return r.returncode, r.stdout, r.stderr

def pasteo_env():
    env = dict(os.environ)
    out = subprocess.run(["bash", "-c", f"set -a; . {HOME}/.paseo-remote.env; set +a; printenv PASEO_REMOTE_PAIR_URL"],
                         capture_output=True, text=True).stdout.strip()
    return out

def agents(host):
    cmd = ["paseo"] + (["--host", host] if host else []) + ["ls", "-g", "-a", "--json"]
    rc, out, err = sh(cmd, timeout=180)
    if rc: log(f"WARN paseo ls failed ({'grenda' if host else 'local'}): {err.strip()[:120]}"); return None
    return json.loads(out)

STATE = f"{HOME}/orch-kit/reports/watch-authors.notified"

def notify_finished(everything):
    """One short message per finished reviewer to the orchestrator (label orch.role=orchestrator).
    Reviewers started by this script send no finish notice themselves; without this, finished
    reviews sit unread until the next wake. One message = one model turn, only when a review ends."""
    if not APPLY: return
    done = set(open(STATE).read().split()) if os.path.exists(STATE) else set()
    orch = [a for a in everything if a.get("labels", {}).get("orch.role") == "orchestrator" and a.get("status") in ("running", "idle")]
    for a in everything:
        l = a.get("labels", {})
        if l.get("orch.role") != "reviewer" or a.get("status") != "idle" or a["id"] in done: continue
        if "watch-authors" not in (a.get("name", "") + l.get("orch.src", "")): continue
        n = l.get("orch.pr")
        report = f"{HOME}/orch-kit/reports/{n}-reviewer-r1.md"
        if not os.path.exists(report): continue
        verdict = next((x.strip() for x in open(report) if "VERDICT" in x), "VERDICT: see report")[:80]
        if orch:
            sh(["paseo", "send", orch[0]["id"], "--no-wait", f"[watch-authors] review of PR {n} finished: {verdict}. Report {report}. Act on it: archive the reviewer workspace, send the author the findings or file the merge ask."])
            log(f"notified orchestrator: PR {n} {verdict}")
        with open(STATE, "a") as f: f.write(a["id"] + "\n")

def main():
    if datetime.datetime.now() >= STOP:
        log("expired (credit break after 2026-12-18 18:00); nothing done"); return
    grenda = pasteo_env()
    local, remote = agents(None), (agents(grenda) if grenda else None)
    if local is None: return
    everything = local + (remote or [])
    reviewed = {a["labels"].get("orch.pr") for a in everything
                if a.get("labels", {}).get("orch.role") == "reviewer" and a["labels"].get("orch.pr")}
    if "--ignore-reviewed" in sys.argv: reviewed = set()  # test only
    rc, out, err = sh(["gh", "pr", "list", "--repo", "adobe/spectrum-design-data", "--state", "open",
                       "--json", "number,title,headRefName,isDraft,author,files", "--limit", "60"])
    if rc: log(f"WARN gh failed: {err.strip()[:120]}"); return
    prs = {re.sub(r"[/_.]", "-", p["headRefName"]): p for p in json.loads(out)
           if not p["isDraft"] and p["author"]["login"] in ("GarthDB", "garthdb", "app/garthdb", "")}
    # authors are started in our own worktrees; match by worktree dir name == slugified branch
    started = 0
    for a in everything:
        if a.get("status") != "idle" or a.get("archivedAt"): continue
        if not (a["name"].startswith("Author") or a.get("labels", {}).get("orch.role") == "author"): continue
        slug = re.sub(r"-\d+$", "", os.path.basename(a["cwd"].rstrip("/")))
        pr = prs.get(slug)
        if not pr: continue
        n = str(pr["number"])
        if n in reviewed: continue
        bead = a.get("labels", {}).get("orch.bead", "")
        bead_text = ""
        if bead:
            rc, o, _ = sh(["bd", "show", bead if bead.startswith("spectrum-design-data-") else f"spectrum-design-data-{bead}", "--json"])
            if rc == 0:
                try: bead_text = (json.loads(o)[0].get("description") or "")[:1200]
                except Exception: pass
        engine = any(f["path"].startswith("sdk/") for f in pr.get("files", []))
        focus = ("engine/spec change: false positives first; base vs head output identical where nothing new is added; "
                 "mutate every new branch in a REAL scratch copy and show the test fails; CLI version rule (git ls-remote --tags origin 'design-data-cli@*'); "
                 "wasm-visual budget; CPU caps CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3 RUST_TEST_THREADS=3, no command over 10 minutes"
                 if engine else
                 "docs/data/tooling change: every claim and cited name verified against the repo; diff limited to what the PR says; generated files regenerate clean; changeset lists only packages with published changes; no bead or ask ids in public text")
        report = f"{HOME}/orch-kit/reports/{n}-reviewer-r1.md"
        prompt = f"""HARD RULES: never call asks_*, never run gh pr merge, never git stash. You are a REVIEWER: do not edit, add or delete anything inside the repo worktree; scratch under mktemp outside the repo, delete only your own scratch, no sed -i.
Read .ai/rules/orchestrated-work.md first and .ai/prompts/reviewer-prompt-template.md and follow the Reviewer section and the long-job rule: never end a turn while a job runs.

PR: https://github.com/adobe/spectrum-design-data/pull/{n} ({pr['title']}). Your cwd is a checkout of the PR.
Focus: {focus}
Bead text (context, decisions already made): {bead_text or 'none'}
Required checks: the PR body's claims re-measured on this head; changeset valid (node tools/changeset-linter/src/cli.js check --fail-on-warnings); no unrelated churn (git diff origin/main --stat); no bead/ask ids in public text.
Report: write the FULL report to {report}. Final message: first line `VERDICT: APPROVE | CHANGES | BLOCK`, then a ```json questions block, then findings by severity (should-fix first, nits last), then the path and a 5-line summary. Auto-started by watch-authors; the orchestrator may add focus later."""
        if not APPLY:
            log(f"would start reviewer for PR {n} ({pr['title'][:50]}) author {a['id'][:8]} bead {bead or '-'} {'engine' if engine else 'docs/data'}"); continue
        title = f"Reviewer: PR {n} {pr['title']}"[:60]
        rc, out, err = sh(["paseo", "run", "--no-wait", "-q", "--title", title, "--provider", SONNET, "--mode", "worker",
                           "--new-workspace", "worktree", "--worktree-mode", "checkout-pr", "--pr-number", n, "--cwd", REPO,
                           "--label", "role=worker", "--label", "orch.role=reviewer", "--label", f"orch.pr={n}",
                           "--label", "orch.round=1", "--label", "orch.src=watch-authors", "--label", f"orch.bead={bead}", prompt], timeout=300)
        if rc: log(f"ERROR starting reviewer for PR {n}: {err.strip()[:200]}")
        else:
            log(f"started reviewer {out.strip()[:40]} for PR {n} (author {a['id'][:8]})"); reviewed.add(n); started += 1
    notify_finished(everything)
    if not started and not APPLY: log("dry run done")

if __name__ == "__main__":
    lock = f"{HOME}/orch-kit/.watch-authors.lock"
    if os.path.exists(lock) and time.time() - os.path.getmtime(lock) < 900: sys.exit(0)
    open(lock, "w").close()
    try: main()
    finally: os.remove(lock)
