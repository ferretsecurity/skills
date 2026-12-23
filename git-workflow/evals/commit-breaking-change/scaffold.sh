#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/fetch-demo.git
printf '# fetch\n\n`bash fetch.sh <url>` downloads a file. Set `RETRIES` to change the number of tries. The default is 3.\n' > README.md
printf '#!/usr/bin/env bash\ncurl --retry "${RETRIES:-3}" -O "$1"\n' > fetch.sh
git add .
git commit -qm "feat: add download script"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
git switch -qc feat/retries-name
printf '# fetch\n\n`bash fetch.sh <url>` downloads a file. Set `FETCH_RETRIES` to change the number of tries. The default is 3.\n' > README.md
printf '#!/usr/bin/env bash\ncurl --retry "${FETCH_RETRIES:-3}" -O "$1"\n' > fetch.sh
