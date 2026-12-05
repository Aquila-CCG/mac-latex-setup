---
name: mac-latex-setup
description: Set up and verify a local academic LaTeX environment on macOS with MacTeX or existing TeX Live, VS Code LaTeX Workshop, save-to-build, side PDF preview, and Chinese and English example documents. Use for new Macs or repair of these setup components.
---

Run the bundled setup on the target Mac. Use the local Mac environment and report checks based on its actual output.

~~~sh
/bin/bash scripts/setup.sh
~~~

Resolve the script path relative to this skill folder. The default destination is the target user's Documents/Academic-Workspace. An absolute path argument selects a different destination. Use `--check` alone for inventory without installation or workspace changes. If an existing workspace needs repair, inspect and merge only the relevant settings with authorization. The installer preserves existing workspace contents and verifies compilation in a scratch copy.

Reuse the bundled CLI when VS Code is present and the terminal lacks `code`. If VS Code is absent, the script downloads and verifies Microsoft's signed app and installs it in ~/Applications. The script detects existing TeX Live and installs only missing packages when possible. A Mac without TeX downloads the signed MacTeX installer from CTAN. Where Codex cannot run interactive sudo, have the user run the same command in Terminal and handle macOS administrator authorization there. If a package repository is from a different TeX Live year, use a matching official historic repository with authorization, or agree on an upgrade. Keep existing Python, Conda, shell profiles, and global VS Code settings intact.

If a team template is supplied, use a separate project, preserve its layout and intended engine, and validate it with its own build command. The two included example projects under examples/zh and examples/en are smoke tests. Local editing and compilation work without Git. Set up Git or GitHub only when requested, verify account and destination before creating a remote or pushing, and keep credentials outside tracked files.

For a stale preview, compare PDF timestamps and the LaTeX Workshop output. A `% !TeX program` comment can bypass the latexmk recipe, leading to a root-level PDF while the preview reads `build/main.pdf`. The starter disables build magic comments and uses a workspace recipe with an explicit TeX path. After the script succeeds, open the folder in VS Code, run **LaTeX Workshop: View LaTeX PDF file**, and save a sample edit to confirm the right-hand preview refreshes. Report UI verification separately from command-line compilation.
