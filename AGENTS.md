# Agent walkthrough

The human walkthrough is in [README.md](README.md). Work only on the stage
the developer requests. Preserve the configured scan policy and tests.

1. Run a full baseline scan. Expect one Semgrep finding for full-event
   logging and one Checkov finding for missing S3 versioning.
2. When asked to fix the static findings, remove the full-event log in
   `app/intake.js` and enable S3 bucket versioning in `infra/main.tf`.
   Preserve upload behaviour. Verify that a full scan passes.
3. When asked to verify behaviour, run `npm test`. The test for empty
   uploads should still fail at this stage. Report what the handler tried to
   write. If the developer requests a Strands review, give the review command
   a saved scan report, `--context acceptance-criteria.md`, and
   `--context app/intake.js`.
4. When asked to fix the behaviour, skip writes for zero-byte objects while
   preserving writes for nonempty uploads. Run the full scan and `npm test`
   again. Report the two outcomes separately.

## Scan workflow

Use `npx --yes northxlabs/humbler` for agent-run commands unless the developer
supplies a local command prefix. Start with `--agent-help`.

If npm reports that its cache is unwritable, create a writable temporary
directory with `mktemp -d`. Retry with
`npx --yes --cache <absolute-temp-path> northxlabs/humbler --agent-help` and reuse
that absolute cache path on every Humbler invocation for the rest of the
walkthrough, including across tool calls. Keep the cache outside the checkout.
Handle this retry yourself and continue with the requested scan.

Start or reuse the scanner with `npx --yes northxlabs/humbler start .`, adding the
cache option if needed. If the IDE requires approval for GitHub access, Docker,
or localhost, request it for the specific command.

After editing application or Terraform code, run a focused scan with
`npx --yes northxlabs/humbler check --include <changed-path>`. Save the run ID and use
`npx --yes northxlabs/humbler status <run-id>` to inspect the result while you work.
Run `npx --yes northxlabs/humbler check` against the final saved files before handoff.
