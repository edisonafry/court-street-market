---
name: "source-command-improve-loop"
description: "One improvement cycle — audit if needed, implement one backlog item with Haiku agents, build, commit and push to the auto-improve branch."
---

# source-command-improve-loop

Use this skill when the user asks to run the migrated source command `improve-loop`.

## Command Template

Run **one** improvement cycle for Court Street Market. Keep your own messages short; the Haiku agents do the work.

1. **Check the branch.** Run `git branch --show-current`. If it isn't `auto-improve`, stop and say: "Run this loop in the auto-improve worktree, not on main." Never commit to main from this loop.

2. **Stay current.** Run `git fetch origin -q && git merge origin/main --no-edit -q`. If the merge has conflicts, run `git merge --abort` and stop with a one-line explanation.

3. **Refill the backlog.** Count unchecked `- [ ]` items under `## Open` in `docs/improvement-backlog.md`. If there are fewer than 3, use the **app-auditor** agent to add more.

4. **Pick one item.** Take the first unchecked item under `## Open`.

5. **Implement it.** Use the **app-improver** agent and give it that item's full text as its task.

6. **Verify it yourself.** Don't trust the agent's report alone:
   ```bash
   xcodebuild -project CourtStreet.xcodeproj -scheme CourtStreet -destination 'generic/platform=iOS Simulator' -derivedDataPath build build 2>&1 | grep -E "error:|BUILD"
   ```
   Check `git diff --stat` too: only Swift files under `CourtStreet/` (and the backlog) may change, with no more than about 120 changed lines.

   **Review gate:** if the `ecc:swift-reviewer` agent is available (it comes with the ECC plugin), ask it to review `git diff -- CourtStreet` for crashes, wrong math, and state that can get stuck, skipping style. If it reports a **high-severity** problem in the change, treat the cycle as failed (step 7, "Otherwise") and put its one-line reason in the Blocked entry. Medium or low findings don't block; mention them in the commit message body. If the agent isn't available, skip this gate.

7. **Record the result.**
   - **Build passed, the diff looks right, and the review gate passed:** in the backlog, change that item's `- [ ]` to `- [x]`, move it under `## Done` with today's date, and commit everything with the message `auto: <item title>`. Then `git push -q origin auto-improve`.
   - **Otherwise:** run `git checkout -- CourtStreet`, move the item under `## Blocked` with a short reason, commit only the backlog with `auto: blocked <item title>`, and push.

8. **Report** in one line: what changed (or why it was blocked), and how many items are still open.
