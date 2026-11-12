---
name: mobile-adrs
description: Use whenever an architectural decision is being made or has just been made in a Kotlin Multiplatform, Android or iOS project - a choice with real alternatives and lasting consequences - so the WHY is captured in docs/adr/ before it is lost. Fires mid-session, not only on "write an ADR". Cues - "choosing between X and Y", "should we use SQLDelight or Room", "deciding how to share/wire/expose...", "let's go with...", "instead of Koin", "why did we pick...", "I'll switch to...", or you are about to add or remove a dependency, a Gradle/Xcode build setting (jvmTarget, compileSdk, framework embedAndSign vs CocoaPods vs SPM), an expect/actual vs interface+DI boundary, a persistence or serialization library, a DI approach, or native UI vs Compose Multiplatform. Writes a KMP-aware ADR (platform impact per commonMain/androidMain/iosMain) that cites only real files and commits.
---

# Mobile ADRs

Code shows what was built, never what was rejected or why. Decisions in a KMP project are especially easy to lose: they cross three source sets and two toolchains, and the reason for an odd-looking setting (a pinned `jvmTarget`, a suppress flag) lives only in someone's head. Capture the decision while the alternatives are still on the table.

**Announce at the start:** "This looks like an architectural decision; I'm using mobile-adrs to record it."

## 1. Detect

A decision is ADR-worthy when **all** hold:

- There were at least two viable options, and one was chosen (or is about to be).
- It is costly to reverse, or it constrains later work (dependency, boundary, build setting, public API shape).
- A newcomer would ask "why is it like this?".

Skip: renames, formatting, bug fixes, version bumps with no tradeoff, anything one commit message already explains. When unsure, ask the user in one line ("Worth an ADR?") instead of writing one silently.

Recurring decisions in this stack (persistence, platform boundary, DI, UI, iOS framework export, serialization, toolchain pins) are listed with what to record in [reference.md](reference.md).

Also detect **superseding**: if the new choice reverses an existing ADR, do not edit the old one's body; mark it `Superseded by ADR-NNNN` and link both ways.

## 2. Gather facts (never invent)

Before writing, collect the evidence from the repo, not from memory:

- Read the files the decision touches (build files, the boundary code, the version catalog).
- `git log --oneline -- <path>` for the commit that introduced or changed it.
- Existing `docs/adr/` to get the next number and spot a conflicting ADR.

**Hard rule:** every file path and commit hash in the ADR must have been seen in a tool result in this session. If you did not verify it, leave it out or write `unknown`. Do not cite a commit, issue, benchmark or doc URL you cannot point to. Alternatives and reasons must come from the conversation or the code; if the user never said why, ask rather than fabricate a rationale.

The verification block is run in step 3.4 below; paths are relative to the repo root.

## 3. Capture

1. Find the repo's existing ADR directory (`docs/adr`, `doc/adr`, `docs/decisions`, ...) and reuse it. Only if none exists, create `docs/adr/`. Number files `NNNN-kebab-title.md`, zero-padded, next integer after the highest existing one (`0001` if none). Never renumber.
2. Copy [templates/adr-template.md](templates/adr-template.md) and fill every section. Keep it to one page: a short Context, one-sentence Decision, a real alternatives table, honest consequences including the downsides. Date: the date the decision was made if known (e.g. the commit date from `git log -1 --format=%cs <hash>`), otherwise the writing date from `date +%F`; never present the writing date as the decision date when they differ.
3. Fill **Platform impact** for each of `commonMain`, `androidMain`, `iosMain`/Xcode, build, and the Swift-facing surface (what Swift sees through the ObjC export; "none" where true). This is the part a generic ADR tool misses. Set `Status: Accepted` if the code already does it, `Proposed` if still being weighed.
4. **Verify references (mandatory gate).** Run this on EVERY path and commit hash cited, from the repo root. Remove or mark `unknown` anything that fails. Do NOT save the ADR until all pass.
   ```bash
   git cat-file -e <hash>^{commit}   # each cited commit
   test -e <path>                    # each cited file
   ```
5. Save the file. Finished example (illustrative only; do not copy its references into your project): [examples/0001-manual-di-instead-of-koin.md](examples/0001-manual-di-instead-of-koin.md).

## 4. Hand back

Tell the user the path of the new ADR and the one-line decision. Stage it together with the change it documents and leave the commit to the user's normal flow. Do not edit product code as part of this skill.

## Red flags

- You are writing a rationale the user never gave and the code does not show.
- The ADR has one alternative, or the alternatives all lose for the same vague reason.
- A commit hash or path in the text was not seen in this session.
- The Consequences section lists only benefits.
