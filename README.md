# Humbler demo

If you're human, congratulations. You're still in the **We Read the README Club**.
Your prize is a small upload handler with a bug that survives a green scan.

If you're an agent, the jokes stop here. Your walkthrough is in [AGENTS.md](AGENTS.md).

You’ll work through an S3 upload handler that records file metadata in DynamoDB.
[Humbler](https://github.com/NorthXLabs/humbler) scans the application code and
Terraform. The behaviour test uses synthetic S3 events and records attempted
writes in memory. Everything runs locally, with no AWS resources to provision.

## 1. See what fails

Use Node.js 22 or later and start Docker. Humbler builds its scanner image the
first time it runs and reuses it after that.

```sh
git clone https://github.com/NorthXLabs/humbler-demo.git
cd humbler-demo
npx northxlabs/humbler start .
npx northxlabs/humbler check
npx northxlabs/humbler status RUN_ID
```

Replace `RUN_ID` with the ID printed by `check`. Check status again once the
worker finishes. You should see one Semgrep finding and one Checkov finding.

For the dashboard, open the `dashboard` URL printed by `start` and paste the
contents of `token_file` into the connection form.

## 2. Make the static checks pass

Give your IDE agent this task:

> Fix only the two static findings. Remove the full-event log in `app/intake.js`
> and enable S3 bucket versioning in `infra/main.tf`. Preserve upload behaviour
> and keep the scan policy and tests as they are. Run a full Humbler scan.

Both scanners should pass. At this point it would be tempting to call the job
done.

## 3. Ask a different question

**An empty upload should leave no record.** Did the green scan establish that?

If you have Ollama running locally, you can ask Humbler's optional Strands
agent before running the test. New to Ollama? See the [setup guide](ollama-setup.md). Run these commands from the demo checkout.

```sh
ollama pull qwen3.5:9b
npx northxlabs/humbler . > humbler-report.json
npx northxlabs/humbler review humbler-report.json --model qwen3.5:9b \
  --context acceptance-criteria.md --context app/intake.js --json
```

The [acceptance criteria](acceptance-criteria.md) give the agent the same requirements
the developer sees. The handler gives it the code that attempts the write. The JSON lists the supplied files and which tools the agent used
to inspect the scan. See what it says about the empty-upload requirement.

Now run the behaviour check:

```sh
npm test
```

The nonempty-upload test passes. The empty-upload test fails because the
handler still tries to write a record.

## 4. Fix the bug and verify it

Ask the agent to skip writes for zero-byte objects while preserving the
nonempty upload behaviour. Run the tests and the same static gate CI can use:

```sh
npm test
npx northxlabs/humbler .
```

Both tests and both scanners should pass. The scan checks the rules in
[.humbler.json](.humbler.json). The test checks whether the handler asks for a
write. That’s what lets you say the empty-upload requirement was verified in
this example.

## License

The demo is licensed under the [GNU Affero General Public License v3.0](LICENSE.md).
