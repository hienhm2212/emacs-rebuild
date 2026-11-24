## Workflow

- Read the spec and implement only the step I name. Add nothing beyond it.
- Check your work lightly:
  - Emacs starts without errors
- Don't build test projects or drive the UI. I check the behavior myself after the restart.
- Run the agent in a separate terminal split.
- Before a step that adds packages, list the packages it will install and wait for my confirmation.

## The config

- We use Emacs in both GUI and TUI (`emacs -nw`). Every step must work in both.
- Two machines, one identical config: macOS (personal laptop) and Linux (work laptop).
  Machine differences are detected in code (`system-type`), never by editing the config.
- Always prefer built-in options. Add a package only when the built-in is clearly worse.
- Check Emacs 31 NEWS (`C-h n`) for new built-ins before picking a package or setting.

# 0 Prerequisites (Mac done; Ubuntu not checked)

| Need | macOS (personal) | Ubuntu (work) |
|---|---|---|
| 0.1 Emacs 31+ | `brew install emacs` (done) | `sudo snap install emacs --classic` (apt is older than 31) |
| 0.2 git | done | `sudo apt install git` |
| 0.2 C compiler (tree-sitter grammars) | Xcode CLT (done) | `sudo apt install build-essential` |
| 0.2 ripgrep | done | `sudo apt install ripgrep` |
| 0.2 aspell (flyspell) | `brew install aspell` (done) | `sudo apt install aspell aspell-en` |
| 0.2 gnupg (encrypted ~/.authinfo.gpg, 6.3) | `brew install gnupg` | `sudo apt install gnupg` |
| 0.3 Language servers, debuggers (5.10) | brew / npm / gem / dotnet | apt / npm / gem / dotnet |
| 0.4 Nerd Font (JetBrainsMono + Symbols) | done | unzip into `~/.local/share/fonts`, then `fc-cache -f` |

- tree-sitter CLI is optional; Emacs builds grammars with the C compiler.
- Ubuntu notifications (7.6) need a desktop session with D-Bus (default on Ubuntu Desktop).

# 1 Foundation

## 1.0 Packages (done)
- package.el + use-package (both built in)
- Archives: GNU ELPA, NonGNU ELPA, MELPA

## 1.1 Layout (done)
- `~/.emacs.d/`: the config root folder
  - `early-init.el`, `init.el`: entry points loaded first
  - `modules/`: my config lives here
    - Each package group gets its own file (e.g. `lf-ui.el`). Prefix "lf-" because my nickname is Little Fox.

## 1.2 Leader and basics (done)
- Leader is `C-c`
- Indent is 2 spaces, no tabs

## 1.3 Housekeeping (done)
- `custom-file` in its own file, so Customize stops writing into `init.el`
- Backup and auto-save files go to one folder, not next to the edited files
- `savehist-mode`: keep minibuffer history across restarts
- `recentf-mode`: remember recent files

# 2 UI

## 2.0 Frame (done)
- No menu bar, tool bar or scroll bars (set in `early-init.el`, no flash at startup)
- macOS GUI keeps its menu bar: it lives in the system top bar and takes no frame space

## 2.1 Theme and font (done)
- Theme: ef-themes, `ef-autumn`
- GUI font: JetBrainsMono Nerd Font (TUI uses the terminal's font)

## 2.2 Icons (done)
- nerd-icons

## 2.3 Buffer look (done)
- Line numbers in `prog-mode` (`display-line-numbers-mode`)
- Highlight the current line (`global-hl-line-mode`)
- Highlight matching parens (`show-paren-mode`) and auto-insert closing parens (`electric-pair-mode`)
- Column number in the modeline (`column-number-mode`)

## 2.4 Scrolling (feel like nvim) (done)
- Scroll line by line at the edge, never jump-recenter (`scroll-conservatively` 101)
- Keep 8 lines of context above/below the cursor (`scroll-margin` 8, like nvim `scrolloff`)
- GUI: smooth pixel scrolling for trackpad/mouse (`pixel-scroll-precision-mode`)
- GUI: animate page scrolls `C-v` / `M-v` (`pixel-scroll-precision-interpolate-page`)
- Half-page scroll, like nvim `C-d` / `C-u`: `C-v` / `M-v` scroll half a page (`C-d` and `C-u` keep their Emacs meaning)
- TUI: no pixel scrolling; margin, line-by-line and half-page scrolling still apply

## 2.5 Modeline (done)
- Built-in modeline
- Hide minor modes with `mode-line-collapse-minor-modes` (Emacs 31)

## 2.6 Tab bar (done)
- `tab-bar-mode` (one tab per window layout)
- macOS: Cmd-W closes the current tab; with one tab, closes the current buffer

## 2.7 Dim inactive windows (done)
- dimmer.el

## 2.8 Key hints (done)
- which-key (built in since Emacs 30): show available keys after a prefix like `C-c`

## 2.9 Dashboard (done)
- enlight: minimal start screen with a menu (recent files, projects, config)

# 3 Completion and navigation

## 3.1 Minibuffer (done)
- Vertico: vertical completion UI
- Orderless: match space-separated words in any order
- Marginalia: notes next to candidates
- Consult: search and navigation commands

## 3.2 Navigation (done)
- Avy: jump to visible text
- imenu through `consult-imenu`

## 3.3 Act on results, bulk edit (done)
- embark: actions on the thing at point or the current candidate (`C-.`, `C-c x` in TUI)
- embark-consult: export Consult results (e.g. `M-s r` ripgrep) to a buffer
- wgrep: edit that buffer, save to change every file

# 4 Editing

## 4.1 Indent guides (done)
- indent-bars (character mode in TUI)

## 4.2 Rainbow (done)
- rainbow-delimiters in `prog-mode`

## 4.3 Whitespace (done)
- whitespace-mode showing only trailing whitespace and tabs

## 4.4 Multiple cursors (done)
- multiple-cursors

## 4.5 Move and duplicate lines (done)
- move-text: `M-<up>` / `M-<down>` move the line or region
- `duplicate-dwim` (built in): duplicate the line or region

## 4.6 Snippets (done)
- yasnippet + yasnippet-snippets (Eglot uses yasnippet to expand LSP snippets)

## 4.7 Spell check (done)
- flyspell (built in) with aspell
- `flyspell-mode` in text buffers, `flyspell-prog-mode` in code (comments and strings only)

# 5 Programming

## 5.0 Environment (done)
- exec-path-from-shell: GUI Emacs gets the shell's PATH
- envrc: per-project environment (direnv / mise)

## 5.1 Tree-sitter (done)
- Built in (Emacs 31): `treesit-enabled-modes` t, `treesit-auto-install-grammar` 'ask

## 5.2 Code completion (done)
- corfu: completion popup (works in TUI on Emacs 31)
- cape: extra completion sources (files, dabbrev, ...)
- nerd-icons-corfu: icons in the popup

## 5.3 LSP (done)
- eglot (built in)
- Keys under `C-c e`: rename, code actions, format (`C-c l` stays Org store-link)

## 5.4 Jump to definition (done)
- xref (built in, fed by Eglot): `M-.` definition, `M-?` references, `M-,` back
- consult-xref for the results list

## 5.5 Docs (done)
- eldoc (built in): signature/doc in the echo area
- `C-h .`: full doc at point
- helpful: richer Emacs help pages

## 5.6 Diagnostics (done)
- flymake (built in, fed by Eglot)

## 5.7 Formatting (done)
- apheleia: format on save (prettier, gofmt, rubocop, csharpier, ...)

## 5.8 Debugging (done)
- dape (debug adapter client)

## 5.9 Projects (done)
- project.el (built in, `C-x p`)

## 5.10 Languages (done)
Built-in tree-sitter modes unless noted.

| Language | Mode | LSP server | Debugger | Extras |
|---|---|---|---|---|
| Go | go-ts-mode | gopls | delve | |
| Ruby / Rails | ruby-ts-mode | ruby-lsp | rdbg | inf-ruby, rspec-mode |
| TypeScript / TSX / JS | typescript-ts-mode, tsx-ts-mode, js-ts-mode | typescript-language-server | js-debug | flymake-eslint |
| C# | csharp-ts-mode | csharp-ls | netcoredbg | |
| HTML | mhtml-ts-mode (Emacs 31 default; derived from html-ts-mode) | vscode-html-language-server | | emmet-mode |
| ERB templates | web-mode (package) | | | emmet-mode |
| CSS | css-ts-mode | vscode-css-language-server | | |
| JSON | json-ts-mode | vscode-json-language-server | | |
| YAML | yaml-ts-mode | yaml-language-server | | |
| Bash | bash-ts-mode | bash-language-server | | |
| Markdown | markdown-mode (package; gfm-mode for READMEs). Not markdown-ts-mode: experimental, can crash | | | |
| SQL | sql-mode | | | |
| Python | python-ts-mode | basedpyright | debugpy | ruff: format (apheleia) + lint (flymake-ruff) |
| Dockerfile | dockerfile-ts-mode | | | |
| Terraform / HCL | terraform-mode (package) | terraform-ls | | |
| Makefile | makefile-gmake-mode | | | |
| GitHub Actions / Kubernetes YAML | yaml-ts-mode | yaml-language-server with schemas | | |
| Rust | rust-ts-mode | rust-analyzer | codelldb | |

## 5.11 HTTP requests (done)
- verb: send HTTP requests from Org files

## 5.12 Remote files (done)
- TRAMP (built in): `/ssh:host:/path`, `/sudo::/etc/hosts`, `C-x x @` re-open as root (Emacs 31)
- Speed: no lock files or VC checks on remote files, reuse ssh connections

# 6 Tools

## 6.1 Git (done)
- magit
- forge: GitHub/GitLab issues and PRs inside Magit (token from 6.3)
- diff-hl: changed lines in the fringe (margin in TUI), jump between changes

## 6.2 Terminal (done)
- eat: terminal inside Emacs

## 6.3 Secrets (done)
- auth-source (built in) reads tokens from encrypted `~/.authinfo.gpg`; never put tokens in the config
- GPG passphrase asked in the minibuffer (works in TUI)

# 7 Org

Workflow: capture everything into the inbox, process the inbox every day before
opening Jira, work from the "Today" agenda. Jira stays the source of truth for
ticket status; Org holds my next steps and notes.

## 7.0 Files and basics (done; Mac iCloud link still to do)
- `org-directory`: `~/org` on both machines
  - Mac: `~/org` is a link to beorg's iCloud folder (iPhone sync)
  - Linux (work): plain `~/org`, never synced anywhere
- Files:
  - `inbox.org`: everything lands here first (Emacs and iPhone)
  - `tasks.org`: refiled tasks, under `* DevOps`, `* Maintainer`, `* Personal`
  - `journal.org`: daily devlog, Year > Month > Day
  - `notes/`: Denote notes
  - `archive/`: finished tasks
- Indented outline view (`org-indent-mode`), soft wrap (`visual-line-mode`)
- `global-auto-revert-mode`: reload files changed outside Emacs (iPhone edits)
- Keys: `C-c a` agenda, `C-c c` capture, `C-c l` store link

## 7.1 Look (done)
- org-modern: headings, TODO labels, tags, tables, code blocks
- org-appear: show emphasis markers only when the cursor is on them

## 7.2 Task states (done)
- `TODO` `NEXT` `WAIT` | `DONE` `CANCELLED`
- Ask for a note when moving to `WAIT` or `CANCELLED`; record a timestamp on `DONE`
- iPhone: enter the same states in beorg's settings

## 7.3 Refile (done)
- Targets: the area headings and their children in `tasks.org`
- Pick the target with Vertico (full outline path)

## 7.4 Capture (`C-c c`) (done)
- `t` Task -> `inbox.org`
- `j` Jira ticket -> `tasks.org` > Maintainer; asks for the key, adds the `jira:` link and a NEXT step
- `d` Devlog -> `journal.org`, today's date
- `m` Meeting -> `journal.org`, today's date
- `n` Note -> new Denote note

## 7.5 Agenda (done)
- Agenda files: `inbox.org`, `tasks.org`
- "Today" view (`C-c a d`), in order:
  1. Inbox items to process
  2. Today: deadlines and scheduled tasks
  3. NEXT tasks

## 7.6 Inbox nudge (done)
- Every day at 10:00, a desktop notification if `inbox.org` has items
- macOS: native notification; Linux: desktop notification (built-in `notifications`)
- Emacs stays open all day, so a timer inside Emacs is enough

## 7.7 Notes (done)
- denote (v4) + consult-denote, notes in `~/org/notes/`
- Keyword `runbook` for procedures: steps, links to scripts in their git repos, runnable shell blocks

## 7.8 Jira (done)
- `jira:` link type: `[[jira:OPS-123]]` opens the ticket in the browser (base URL set at this step)
- ox-jira: export Org text to Jira markup for comments and descriptions

## 7.9 Code blocks (done)
- Org Babel: shell, Python, Ruby, JS, SQL

## 7.10 Export (done)
- Built-in HTML and Markdown export

## 7.11 Archive (done)
- Archive finished tasks from `tasks.org` to `archive/`

# 8 Dired

## 8.0 Basics (done)
- Listing: human-readable sizes, folders first (`-alh --group-directories-first`; macOS uses `gls` from coreutils)
- `dired-dwim-target`: copy/move to the other Dired window
- One Dired buffer at a time; auto-refresh listings
- Delete to trash; recursive copy without asking, recursive delete asks once
- Details hidden by default (`(` toggles)
- wdired (built in): `C-x C-q` edit names, `C-c C-c` apply
- `C-x C-j`: Dired at the current file

## 8.1 Look (done)
- nerd-icons-dired: file-type icons
- diredfl: colors for file types, permissions, dates

## 8.2 Tree view (done)
- dired-subtree: `TAB` expands a folder in place
