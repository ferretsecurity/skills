_Release notes list only what a user of the release notices: something they can now do, something that works differently, or something that no longer breaks. Refactoring, tests, CI, and docs for contributors stay out. Sort by the effect on users, not by commit type or file type. Remove empty sections and all hints before publishing._

## Breaking changes

_One bullet per change that needs action from users. Each bullet says what changed, naming exactly what users see, such as a command, function, endpoint, setting, or default; who is affected; what to do, as a command or config change they can copy; and how to keep the old behavior, if there is a way. For a removal, name the release that deprecated it._

## Security

_One bullet per fixed vulnerability: what an attacker could do, in one plain sentence; the affected versions; the severity, with the CVSS score when available (the number only, not the vector), and the GHSA or CVE ID with a link to the advisory, when one exists; and what users should do: upgrade, or a workaround for those who cannot yet. No exploit details._

## Added

_New things users can do or use that they could not before. One bullet each: name it the way users see it (a command, function, endpoint, setting, screen, page, or supported format) and say what it lets them do. Add a short example when the name alone does not make it clear._

## Changed

_Things that already existed and now work differently, while users need to do nothing. One bullet each: what users see now, and how it differs from before. Examples: clearer error messages, a better output layout, faster loading (give a number if you have one), a dependency update that users notice. If users must change something, the item goes under Breaking changes instead._

## Deprecated

_Things that still work in this release but will be removed later. One bullet each: name it the way users see it, say what to use instead with a short example, and say when it will be removed if the maintainers have decided. If users now see a warning when they use it, say so._

## Fixed

_Bugs in an earlier release that this release repairs. One bullet each: the symptom as users saw it (an error, wrong output, a crash, a slowdown), and when it happened, if not always. Link the issue when there is one. Vulnerability fixes go under Security._

**Full changelog:** `<previous-tag>...<new-tag>`
