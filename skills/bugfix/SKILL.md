---
name: bugfix
description: Fix a bug by reproducing it, finding the root cause with evidence, locking it in with a regression test and verifying where it showed up. Use when asked to fix a bug, a crash, a failing test or wrong behaviour.
argument-hint: "<the bug: symptom, where it shows, how to trigger it>"
---

The bug is described after this skill or earlier in the conversation.

1. **Reproduce.** Get a failing test or an exact command, input or click path that shows the bug. If you cannot reproduce it, stop and report what you tried and what you need.
2. **Narrow down.** Bisect rather than read broadly: `git bisect` against a known-good commit, halve the input, or add one log line at a time between the trigger and the symptom. Use one scout subagent only when the search spans code you have not mapped.
3. **Name the cause with evidence**: the line, the state and the trace or output that shows it. A plausible story is not a cause.
4. **Attack the premise.** If two fixes that share an assumption have failed, test that assumption before writing a third.
5. **Fix the cause** with the smallest change. A guard is a fix only when the state it guards is legitimate; otherwise find where the bad state comes from. Check other callers of what you changed.
6. **Lock it in.** Add a test that fails before the fix and passes after, asserting behaviour a caller can see.
7. **Verify where it showed up**: the UI, the device, or the command the user ran, not only the unit test.

If the same class of bug has come up before, say so and suggest the `correct` skill.

## Output

Cause and its evidence, the fix, the test, how it was verified on the original surface, and anything left unverified.
