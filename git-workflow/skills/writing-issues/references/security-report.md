# Private security report

Follow this when a problem is, or can be, a vulnerability. The reporter is the user. The report stays private until the maintainers publish it.

Until then, put no detail of it in a public issue, comment, pull request, commit message, branch name, or search query.
When the user wants to fix it too, follow rule 10 in `references/rules.md` in this skill's base directory.

## 1. Find the private channel

Take the first that exists:

1. `SECURITY.md` in `.github/`, the root, or `docs/` of the repository, else in the public `<owner>/.github` repository. Follow its channel, format, and rules.
1. Private vulnerability reporting. It is on when this command prints `true`:

   ```shell
   gh api repos/<owner>/<repo>/private-vulnerability-reporting --jq .enabled
   ```

1. A security link in `contact_links` in `.github/ISSUE_TEMPLATE/config.yml`.
1. None. Tell the user that there is no private channel. Offer a public issue that only asks the maintainers for a private security contact, with no details, not even the affected part. Show it, and create it only after the user says OK.

In a private or internal repository, an issue is not public. Check with `gh repo view <owner>/<repo> --json visibility`. Before you use item 4, tell the user who can read an issue, and ask whether the team tracks vulnerabilities there.

Say which channel you found and where. When you could not check one, say so.
When the user has admin rights on the repository (`gh repo view <owner>/<repo> --json viewerPermission` shows `ADMIN`), a report to themselves is not needed. Tell them to create a draft security advisory on the Security tab with the same text.

Rule 1 on AI use also covers `SECURITY.md`.

Done when: the user knows the channel, or knows that there is none.

## 2. Draft the report

Write the draft to a temporary folder outside the repository, so it cannot end up in a commit.
Use `assets/security_report.md` in this skill's base directory. When the repository or `<owner>/.github` has `.github/VULNERABILITY_REPORT.yml` or `.yaml`, its fields win: fill them, including every required field.

- Reproduce the problem only on the user's machine or on systems that the user owns, with a harmless payload. Never test a live system of another person.
- Give links to exact lines at a commit hash, not at a branch.
- **CWE:** propose the most specific ID for the root cause, and say why. Verify the ID and name, or say that you did not.
- **CVSS:** propose a vector in the latest version, today 4.0, with a one-line reason for each metric. The user confirms or changes it.
- Compute the score from the vector with a calculator, never from memory. Use `https://www.first.org/cvss/calculator/4.0`, or:

  ```shell
  uv run --no-project --with cvss python -c 'from cvss import CVSS4; print(CVSS4("<vector>").scores())'
  ```

- **Severity:** follow the score: 9.0 or higher is critical, 7.0 to 8.9 is high, and 4.0 to 6.9 is medium.
  A lower score is low. The user can set another value.
- Write "Not assessed" for Severity and CVSS when the case is unclear or the user does not want to estimate.

Check every claim with the user (rule 3), and run the proof of concept before the report is sent. Say what you did not run.

Done when: no hint text is left, the draft keeps the private report line at the top, and the user saw it.

## 3. Hand over

Give the user the draft, the channel, and the link: `https://github.com/<owner>/<repo>/security/advisories/new`, or the contact from `SECURITY.md`.
Tell the user to remove the quoted line at the top before sending.
Attach logs, scripts, or videos only through a private channel. A public gist or an unlisted video is public. When `SECURITY.md` forbids attachments, put text in the report instead.

The GitHub form has a box "I used AI assistance to find or write up this report". Tell the user about it, and that you helped write the draft. The honest answer is yes, and the user ticks it. Add an AI line to the report text only when a project rule asks for one (rule 1).

Fit the draft to the channel:

| Draft | GitHub web form | GitHub API |
|---|---|---|
| Sentences under Summary | Summary | `summary` (1024 characters or fewer) |
| Severity, CVSS, CWE lines | Top of Details, or the CWE field when there is one | `cvss_vector_string`, or else `severity`; `cwe_ids` |
| Affected versions | Details | `vulnerabilities[]` |
| Details, Proof of concept, Impact | Fields with the same names | `description`, with all sections (65,535 characters or fewer) |

For an email channel, use the Summary sentences as the subject.

Done when: the user has the draft and knows where to send it.

## 4. Submit through the API, only when the user asks

Submit only when private vulnerability reporting is on, the user asks you to send it, and the user approved the final text.
The API has no field for the AI box. When the project asks about AI use, tell the user, and suggest the web form.

Write `report.json` outside the repository:

```json
{
  "summary": "<summary>",
  "description": "<the report in Markdown>",
  "cvss_vector_string": "<vector>",
  "cwe_ids": ["CWE-22"],
  "vulnerabilities": [
    {"package": {"ecosystem": "go", "name": "github.com/<owner>/<repo>"}, "vulnerable_version_range": "<= 1.4.1"}
  ]
}
```

- Send `cvss_vector_string` or `severity` (`critical`, `high`, `medium`, `low`), never both. Leave out both when the severity is not assessed.
- GitHub advisories support CVSS 3.1 and 4.0, but the API reference does not say which versions `cvss_vector_string` accepts. When the API rejects a 4.0 vector with `422`, send `severity` instead and keep the vector in `description`.
- `ecosystem` is one of `rubygems`, `npm`, `pip`, `maven`, `nuget`, `composer`, `go`, `rust`, `erlang`, `actions`, `pub`, `swift`, or `other`. Leave out `vulnerabilities` when there is no package.

```shell
gh api -X POST repos/<owner>/<repo>/security-advisories/reports --input report.json --jq '{html_url, state, severity, cvss_severities}'
```

Show the user the URL. When the call fails, show the error, and give the user the draft and the web link.

Done when: the user has the report URL, or the draft and the link to send it by hand.
