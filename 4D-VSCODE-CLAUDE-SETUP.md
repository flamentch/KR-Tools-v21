# Setting up a 4D project with VS Code and Claude Code

*Created: 14 December 2026*

This guide takes a 4D developer from nothing to a working setup: VS Code, Claude Code, 4D, the 4D skills, project conventions, Git and GitHub.

You can follow it yourself, or give it to Claude and let it do most of the work.

Replace these placeholders everywhere:

| Placeholder | Meaning |
|---|---|
| `<ProjectName>` | Name of your 4D project |
| `<project-folder>` | Folder that contains `Project/`, `Data/`, `Resources/` |
| `<version>` | Your 4D release, for example `21` or `21 R4` |
| `<full version>` | Exact version and build, for example `21.0 build 21.100362` |

Checked in December 2026. Versions and web pages change, so check again if something does not match.

---

## 0. Using this guide with Claude

### Goal

At the end, your **4D project folder is opened in VS Code** and Claude Code can read, check and change its code, following your conventions, with the history kept in a private GitHub repository. The VS Code folder **is** the 4D project: do not create a separate copy. 4D keeps running the application; VS Code and Claude work on the same files.

### Start

First do sections 1 and 2 yourself (Claude is not available before that). Then put this file in your project folder and type in Claude Code:

```text
Read 4d-vscode-claude-setup-guide.md. It is the instruction to set up this folder
as a 4D project that we maintain in VS Code. Follow it with me from section 3.
Do one section at a time, show me what you will change, and wait for my OK
before installing software, committing, or creating anything on GitHub.
Ask me for my own conventions before writing CONVENTIONS.md.
```

### Order of work

| Section | Step | Who | Done when |
|---|---|---|---|
| 1 | VS Code and extensions | You | 4D-Analyzer and Claude Code are installed, the project folder is open |
| 1 | Workspace file | You | `<ProjectName>.code-workspace` is saved and used to open the project |
| 1 | Settings | Claude, after section 3 | User settings have the right `tool4d.version`, workspace file is filled in |
| 2 | Sign in to Claude Code | You | Claude answers |
| 1 | Code not tokenized | Claude shows the change, you run the method | `"tokenizedText": false` is set and existing code has no tokens |
| 3 | 4D version | You specify it, Claude asks if missing | Full version such as `21.0 build 21.100362` is written down, project mode is confirmed |
| 4 | Base tools | Claude, you for passwords | `git`, `gh` and `code` report a version |
| 5 | Claude Code settings | Claude | `.claude/settings.json` exists |
| 6 | 4D skills | Claude | Claude lists the 4D skills after a restart |
| 7 | `CONVENTIONS.md`, `CLAUDE.md` | Claude drafts, you approve | Both files exist |
| 8 | `Documentation` folder | Claude drafts, you correct | `Database_Organization.md` exists |
| 9 | `.env` | Claude creates `.env.example`, you fill `.env` | No secret is written in the code added |
| 10 | Git | Claude, after your OK | First commit done, `git status` is clean |
| 11 | Private GitHub repository | You sign in, Claude creates | Repository is private and up to date |
| 12 | Final check | Claude and you | Every box is ticked |

### Rules for Claude while following this guide

- Ask the developer for every value written as `<...>`. Do not guess it.
- Detect whether the computer runs macOS or Windows and use the matching commands.
- Check before installing: a tool may already be there.
- Do not overwrite an existing file without reading it and asking.
- Do not change the 4D source code during the setup.
- Never commit `.env`, data files or credentials. This rule is about files **outside** the `Project` folder; the `Project` folder holds the source code and is committed.
- Do not create a GitHub repository or push without the developer's OK. A repository is always private.
- Sign-ins (Claude, GitHub, 4D) are done by the developer, not by Claude.
- Say what was done and what was not after each section.

---

## 1. Open VS Code and install the extensions

Start here.

1. Open **VS Code** (1.94 or later). If it is not installed, download it from <https://code.visualstudio.com>.
2. Choose **File > Open Folder...** and pick your project folder. If you do not have a project yet, create an empty folder.

   The project folder is the one that **contains** folders such as `Data`, `Project` and `Resources`. 4D documentation may call it the **package** folder. Do not open the `Project` folder itself.

   ```text
   <project-folder>/        <- open this one
   ├── Data/
   ├── Project/
   └── Resources/
   ```

3. Open the **Extensions** view (macOS `Cmd+Shift+X`, Windows `Ctrl+Shift+X`).
4. Search for **4D-Analyzer** (publisher 4D) and click **Install**.
5. Search for **Claude Code** (publisher Anthropic) and click **Install**.
6. Save the project as a **workspace** (recommended, see below).

### Save the project as a workspace

Once the project folder is open, it is best to save it as a workspace:

1. Choose **File > Save Workspace As...**
2. Save it in the project folder as `<ProjectName>.code-workspace`.

From then on, open the project with this file (**File > Open Workspace from File...**, or double-click it). The workspace keeps the settings of this project together, appears by name in **File > Open Recent**, and lets you add another folder later, for example a component (**File > Add Folder to Workspace...**).

**Where to save it (best practice):** at the root of the project folder, next to `Data`, `Project` and `Resources`.

```text
<project-folder>/
├── Data/
├── Project/
├── Resources/
└── <ProjectName>.code-workspace
```

- It is committed with the code, so every computer and every developer gets the same settings.
- Its folder path is simply `"."`, so it still works if the project folder is moved or cloned elsewhere.
- It is easy to find.
- Do not save it inside `Project/`, which belongs to 4D.
- Do not put passwords or paths specific to your computer in it.

**Exception:** if one workspace must group several separate repositories (for example your application and a component you develop), save it in the parent folder that contains them. It is then outside both repositories, so it is not committed with either.

### Extensions

| Extension | ID | Needed? | What it does |
|---|---|---|---|
| 4D-Analyzer | `4D.4d-analyzer` | **Required** | Colouring, completion, signature help, live errors |
| Claude Code | `anthropic.claude-code` | **Required** | Claude inside VS Code |
| 4D | `4D.4d` | Recommended | Editors for Roles and HTTP Handlers; also installs the two other 4D extensions |
| 4D Debugger | `4D.4d-debugger` | Optional | Debug from VS Code. Needs **4D Server 20 R8 or later** on the same machine |

If the `code` command is available (see section 4), you can install them from a terminal instead:

```sh
code --install-extension 4D.4d-analyzer
code --install-extension anthropic.claude-code
code --install-extension 4D.4d
```

Marketplace: <https://marketplace.visualstudio.com/items?itemName=4D.4d-analyzer>
Source and settings: <https://github.com/4d/4D-Analyzer-VSCode>

### Settings

Settings go in **two places**.

**1. User settings (your computer).** Open the Command Palette (`Cmd+Shift+P` or `Ctrl+Shift+P`), run **Preferences: Open User Settings (JSON)** and add:

```json
"4D-Analyzer.server.tool4d.enable": true,
"4D-Analyzer.server.tool4d.version": "21",
"4D-Analyzer.server.tool4d.channel": "stable",
"4D-Analyzer.diagnostics.enable": true,
"4D-Analyzer.diagnostics.scope": "Workspace"
```

Add these lines inside the existing `{ }` and keep your other settings. The 4D-Analyzer settings must be here: VS Code ignores them in a workspace or folder settings file.

**2. The workspace file (this project).** Open `<ProjectName>.code-workspace` and set:

```json
{
  "folders": [
    { "path": "." }
  ],
  "settings": {
    "[4d]": {
      "editor.formatOnSave": false
    },
    "[markdown]": {
      "editor.formatOnSave": false
    }
  }
}
```

**Set `tool4d.version` to match your 4D** (section 3 explains how to find your version):

| You use | Value |
|---|---|
| 21 LTS | `"21"` |
| A given R release, for example 21 R4 | `"21R4"` |
| The latest R release of 21 | `"21R"` |

The default, `"latest"`, can be newer or older than your 4D and then report errors that are not real.

Even `"21"` downloads the newest 21.x build, which can be newer than the build you wrote down in section 3 (for example build 100721 for a project on 21.100362). The live errors in VS Code can then differ slightly from what your own build reports. For a reliable baseline, run the syntax check in section 6 with `--tool` pointing at the tool4d of your exact build, and trust that result.

`formatOnSave` is turned off for 4D files so that saving a method does not rewrite lines you did not touch. This is a preference, not a requirement.

### Settings inside 4D

- **Preferences > General > Create .gitignore file**: turn it on if you want 4D to create one (see the template in section 10).
- **Preferences > General > Create package**: uncheck it, so that new projects are created in a plain folder, not a `.4dbase` package (on macOS a package looks like a single file in Finder). It only applies to new projects.
- **Preferences > General > Include tokens in project source files**: **uncheck it** (important, see below).
- **Preferences > Methods > Options > Code editor** (**21 R5 and later only**): choose whether 4D opens code in 4D or in VS Code.

4D and VS Code read and write the same files on disk. Save in one before editing in the other.

### Important: the code should not be tokenized

**Do this before letting Claude or anyone edit code outside 4D.**

When code is tokenized, 4D adds a suffix to commands and constants in the `.4dm` files, for example `ALERT:C41`. That makes the code hard to read and to compare in Git, and a wrong or invented number silently calls a **different** command.

The setting is stored in the project file, `Project/<ProjectName>.4DProject`. It must contain:

```json
"tokenizedText": false
```

Set it by unchecking **Include tokens in project source files** in 4D, or add the line in the `.4DProject` file (close 4D first, and keep the file valid JSON: mind the commas). For example:

```json
{
  "compatibilityVersion": 2100,
  "tokenizedText": false
}
```

Keep the values your file already has; only add or change `tokenizedText`.

If 4D is already open, you will probably need to close the project and reopen it for the change to take effect.

**Convert the existing code.** Changing the setting does not rewrite your methods: each one keeps its tokens until it is saved again. To convert them all at once, you can use this method:
<https://github.com/flamentch/KR-Tools-v21/blob/main/Project/Sources/Methods/KR_Methods_SetCode.4dm>

1. **Back up the project** or commit it in Git first: the method rewrites the code of your methods.
2. In 4D, create a project method named `KR_Methods_SetCode` and paste the code.
3. Run it in interpreted mode. It saves each method again with `METHOD SET CODE`, which follows the `tokenizedText` setting, and restores the date and time of each `.4dm` file. Locked or read-only files are skipped.
4. Check the result with `git diff`, or open a few `.4dm` files in VS Code.

- Disabling tokenization: <https://developer.4d.com/docs/Concepts/methods#disabling-tokenization>
- Saving project source code without tokens: <https://blog.4d.com/saving-project-source-code-without-tokens/>

### Renamed commands between 4D versions

4D sometimes renames commands from one version to the next. Tokens are what let 4D follow such a rename on its own: a tokenized method stores the command number, so 4D shows the new name when you open the project in a newer version. Code saved **without tokens** stores only the name as text. After you move to a newer 4D version, a command that was renamed is no longer found, and you get an "unknown command" error when you check or compile the code.

For example, 4D 20 R7 renamed 22 commands (`Get action info` became `Action info`, `GET MOUSE` became `MOUSE POSITION`, `Session storage by id` became `Session storage`) and deprecated others. The 4D blog says that without tokens you must search and replace the old names in your code yourself.

So when you change 4D version (for example 20 to 21): read the release notes and the list of renamed commands for every version you skip, run the syntax check from section 6 on the new version, and replace any old command name it reports. Do this before editing anything else, and commit first so you can review the changes with `git diff`.

- Commands renaming and deprecations (4D 20 R7): <https://blog.4d.com/simplified-commands-for-cleaner-codebase/>
- Deprecated or removed features: <https://doc.4d.com/4Dv21/4D/21/Deprecated-or-Removed-Features.100-7649141.en.html>
- A command's name can vary between versions (see the `Command name` page): <https://developer.4d.com/docs/commands/command-name>
- Release notes: <https://developer.4d.com/docs/Notes/updates>

### More links

- Code editor and VS Code: <https://developer.4d.com/docs/code-editor/write-class-method>
- Method preferences: <https://developer.4d.com/docs/Preferences/methods>
- General preferences: <https://developer.4d.com/docs/Preferences/general>

---

## 2. Sign in to Claude Code

The VS Code extension installed in section 1 is enough for daily work. You need a Claude account with a Pro, Max, Team, Enterprise or Console plan: the free plan does not include Claude Code.

### Start Claude with your project

1. Open your project (the workspace file) in VS Code.
2. Open **Extensions** in the left bar and click the **Claude Code** icon in the list.
3. You may need to allow Claude to work in this folder: if you see an **Enable (Workspace)** button, click it.
4. Open Claude Code and sign in.

Optionally also install the terminal version:

```sh
# macOS / Linux
curl -fsSL https://claude.ai/install.sh | bash
```

```powershell
# Windows PowerShell
irm https://claude.ai/install.ps1 | iex
```

- Setup: <https://code.claude.com/docs/en/setup>
- VS Code extension: <https://code.claude.com/docs/en/ide-integrations>

### Which model to choose

For 4D coding, **Sonnet 5.5** with **medium** effort is probably fine. It is also a reasonable choice for staying within the tokens allotted to you for the week and for each 5-hour window. The limits depend on your plan; type `/usage` to see how much you have used. Choose it with `/model` in Claude Code (and `/effort` for the effort level). For a hard problem, try a higher effort or a stronger model.

*Written on 14 December 2026. Models change often, so check what is available when you read this.*

---

## 3. Know your 4D version

Open **About 4D** (macOS: **4D** menu; Windows: **Help** menu) and note the version and **build number**.

**Write down your exact version here**, with the build number, in this form: `21.0 build 21.100362` (this is an example, use yours).

```text
My 4D version: <full version>
```

Claude: if this line is not filled in, ask the developer for the full version before going further. Do not guess it, and do not accept only `21`.

| Version shown | Release line |
|---|---|
| `21`, `21.1`, `21.2`, ... | **LTS** (Long Term Support): fixes only, stable |
| `21 R2`, `21 R3`, `21 R4`, ... | **R release** (Feature Release): new features arrive earlier |

This matters for three things:

1. The documentation pages you read (`/docs/21/...`).
2. The tool4d version that VS Code downloads (section 1).
3. What you write in `CLAUDE.md` (section 7).

Do **not** guess the version from `compatibilityVersion` in the `.4DProject` file. It does not identify the build you are running.

Release notes: <https://developer.4d.com/docs/Notes/updates>

### Your project must be in project mode

VS Code, Git and Claude work on text files. A binary database (`.4DB` only) must first be converted to a project in 4D. The architecture page points to "Converting databases to projects" on doc.4d.com.

- Create a new project: **File > New > Project...**
- Open a project: **Open > Local Project...**, then pick the `.4DProject` file inside `Project/`.

---

## 4. Install the base tools

| Tool | Why |
|---|---|
| 4D (your version) | Run and compile the application |
| VS Code (1.94 or later) | Editor (already installed in section 1) |
| Git | Version history |
| GitHub CLI (`gh`) | Create and manage the GitHub repository |
| Python 3 (optional) | Used by some 4D skill scripts |

### Install Homebrew first (macOS only)

Homebrew (`brew`) is the package manager used by the macOS commands below. Check whether you already have it:

```sh
brew --version
```

If the answer is `command not found`, open **Terminal** and run the installer from <https://brew.sh>:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

It asks for your Mac password, so your account must be an administrator. Run it yourself rather than through Claude. It also installs Apple's Command Line Tools if they are missing, which can take several minutes.

On a Mac with Apple silicon (M1 or later), add `brew` to your `PATH` (the installer prints these commands at the end):

```sh
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
```

Then check again with `brew --version`.

### Install the tools

**macOS** (with Homebrew):

```sh
brew install git gh
brew install --cask visual-studio-code   # skip if already installed
brew install python                      # optional
```

**Windows** (PowerShell):

```powershell
winget install Git.Git
winget install GitHub.cli
winget install Microsoft.VisualStudioCode   # skip if already installed
winget install Python.Python.3.13           # optional
```

Check:

```sh
git --version
gh --version
code --version
```

If `code` is not found on macOS, open VS Code and run **Shell Command: Install 'code' command in PATH** from the Command Palette. If you also use another editor built on VS Code, make sure `code` really starts VS Code: run `code --version` and check that the number looks like a VS Code version (for example `1.150.0`). On a machine with Cursor, `/usr/local/bin/code` may link to Cursor. If you cannot change that link without `sudo`, link VS Code's launcher into a folder that comes first in your `PATH`:

```sh
ln -s "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ~/.local/bin/code
```

Open a new terminal, or run `hash -r`, so the shell finds it. To undo it, delete `~/.local/bin/code`.

---

## 5. Claude Code settings

### Permissions

Create `<project-folder>/.claude/settings.json` (shared with the team, committed):

```json
{
  "permissions": {
    "allow": [
      "WebSearch",
      "WebFetch(domain:developer.4d.com)",
      "WebFetch(domain:blog.4d.com)",
      "WebFetch(domain:github.com)",
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(git log *)"
    ],
    "deny": [
      "Read(./.env)"
    ]
  }
}
```

Personal choices go in `.claude/settings.local.json`, which is not committed. Be careful about allowing `git push`, `rm` or all `Bash` commands without a prompt.

The `deny` rule on `.env` only stops Claude's file-reading tool. If your `settings.local.json` allows all `Bash` commands, Claude can still read the file with a shell command such as `cat .env`. Allow only the specific `Bash` commands you need if the secrets matter, and never rely on the `deny` rule alone.

### Optional plugins

These are not needed for 4D. Add them only if you want them. Type the commands in Claude Code:

```text
/plugin marketplace add anthropics/claude-plugins-official
/plugin install postman@claude-plugins-official
/plugin install mattpocock-skills@claude-plugins-official
```

| Plugin | Use |
|---|---|
| `postman` | API collections, mocks and tests, useful if your project calls or serves APIs |
| `mattpocock-skills` | General working methods: diagnosing bugs, code review, test-driven development |

For web interfaces there is also `modern-web-guidance` (`/plugin marketplace add GoogleChrome/modern-web-guidance`, then `/plugin install modern-web-guidance@googlechrome`).

---

## 6. Import the 4D skills

A *skill* is a set of instructions that Claude loads when a task needs it. The 4D skills are published at <https://github.com/miyako/skills>. Add them as a Git submodule. This needs a Git repository: `git init -b main` creates it if there is none (do not commit yet; `.gitignore` comes first, see section 10).

```sh
cd "<project-folder>"
git init -b main          # only if the folder is not a Git repository yet
git submodule add -b dist https://github.com/miyako/skills.git .agents
mkdir -p .claude
ln -s ../.agents/skills .claude/skills
```

Claude Code looks in `.claude/skills/`, hence the link.

On **Windows**, replace the last two lines with the following (run the prompt as administrator, or turn on Developer Mode):

```bat
mkdir .claude
mklink /D .claude\skills ..\.agents\skills
```

Then add an `AGENTS.md` file at the project root containing:

```markdown
Read `.agents/AGENTS.md` for the 4D skills.
```

Restart Claude Code and ask: *"Which 4D skills do you have?"*

### The skills you will use most

| Skill | Use |
|---|---|
| `4dproject` | Project structure, version detection, `.gitignore` |
| `4dlang` | Look up correct 4D syntax |
| `4dlsp` | Check `.4dm` files with the real 4D engine |
| `4dorda` | ORDA queries, entities, saving and locking |
| `4dform`, `4dcss` | Forms and stylesheets |
| `4dcatalog` | Database structure |
| `4dmethods` | Method attributes |
| `4dmodernise` | Replace old declarations and deprecated commands |
| `4dcli` | Run 4D or tool4d from the command line |
| `4dtools` | Download the helper programs the other skills need |
| `4dstartup` | Open the first window of the application without blocking |
| `4dlocalise` | Translate the application with XLIFF files |
| `4daikit` | Call AI models from 4D code with 4D AIKit |
| `4dbugreport` | Prepare a bug report that 4D can act on |

The repository also has skills for demos, localisation and reading other database formats. You do not have to use them.

### Other useful skills

These are general skills, not specific to 4D. All are optional.

| Skill | Where it comes from | Use |
|---|---|---|
| `/code-review`, `/security-review`, `/simplify`, `/init` | Built into Claude Code, nothing to install | Review changes, check security, clean up code, draft `CLAUDE.md` |
| `diagnosing-bugs`, `code-review`, `tdd`, `grilling` | `mattpocock-skills` plugin (section 5) | Hunt a hard bug, review a branch, test first, challenge a plan before coding |
| `repo-native-refactor` | <https://github.com/Natchannnn/repository-engineering-skills> (MIT) | Careful cleanup that keeps behaviour unchanged |

A personal skill goes in `~/.claude/skills/<skill-name>/SKILL.md` and is then available in all your projects. Read a skill before installing it: it gives instructions to Claude and can include scripts.

### 4D reference material from other developers

These two repositories are not skills. They are instruction files that are worth reading, and that you can ask Claude to consult.

**Mathieu Ferry (4D)**: <https://github.com/mathieu-ferry/4D-github-instructions> (MIT). Written for GitHub Copilot. Claude does not load these files by itself.

| File | Topic |
|---|---|
| `4d.instructions.md` | General 4D development |
| `4d.forms.instructions.md` | Form classes, CSS theming, dark mode images |
| `4d.catalog.instructions.md` | Editing `catalog.4DCatalog` |
| `4d.errors.instructions.md` | Errors and limits of the syntax checker |
| `4d.test.instructions.md` | Running tests with tool4d |

**Kirk Brooks**: <https://github.com/KirkBrooks/AI_Project_Templates>. `CLAUDE.md` templates, one per source folder: `Classes`, `Methods`, `Forms`, `TableForms`, `DatabaseMethods`, `Triggers`, plus a general one about the 4D language and ORDA. The repository had **no license file** when checked, so read it for ideas and do not copy it into a shared repository without the author's permission.

To use them, clone them **outside** your project and ask, for example: *"Read the forms guidelines in `<path>` and tell me which of them would help this project."*

Their naming and style rules differ from each other and probably from yours. Add this line to `CLAUDE.md`:

```markdown
CONVENTIONS.md wins over any third-party 4D guideline or skill.
```

### Helper tools

Ask Claude: *"Use the 4dtools skill to install the tools for 4dlsp and 4dlang."* They go in `tools/` inside your project and must not be committed (the `.gitignore` below covers them).

To check the syntax of the whole project:

```sh
tools/4dlsp/tool4d-lsp-stdio check-syntax --workspace Project --tool "<path-to-tool4d-executable>"
```

- Always pass `--tool`, and read the first output line: it names the build used. Without it, an older or newer tool4d may be picked silently.
- tool4d is free and always matches a 4D release (same version and build). See <https://developer.4d.com/docs/Admin/cli>.
- If your project uses 4D components, the checker can report unknown commands or classes when those components are not available to it. See the `4dproject` skill before changing code to "fix" such errors.

### Updating the skills later

```sh
git submodule update --remote .agents
git add .agents
git commit -m "Update 4D skills"
```

Do not edit files inside `.agents/`; your changes would be lost or block updates.

---

## 7. Project instructions: `CONVENTIONS.md` and `CLAUDE.md`

| File | Contains |
|---|---|
| `CONVENTIONS.md` | **Your** coding rules. You must create it. |
| `CLAUDE.md` | What is specific to this project. Claude reads it at every session. It imports `CONVENTIONS.md`. |

### 7.1 `CLAUDE.md`

```markdown
# <ProjectName> – 4D project instructions

4D v<version> project (`Project/Sources/Methods/*.4dm`, forms in `Project/Sources/Forms`).
Follow these rules for every change.

## Shared conventions

Variable naming, code style, working rules and 4D documentation links are in
CONVENTIONS.md. They apply to every change.

@CONVENTIONS.md

Target: 4D <full version>. Use the `/docs/21/` documentation pages.

## Database

Before working on data, read Documentation/<ProjectName>/Database_Organization.md.
Keep it up to date.

## Project notes

- What the application does:
- External systems it talks to:
- Things never to do:
```

Keep it short (under 200 lines). Documentation: <https://code.claude.com/docs/en/memory>

### 7.2 `CONVENTIONS.md`

This is a starting example. **Change it to match how you actually code.** Claude can also read some of your existing methods and draft it from them.

````markdown
# Coding conventions

## Variable naming

Local variables and parameters are camelCase with a type suffix:

| Type | Suffix | Type | Suffix |
|---|---|---|---|
| Text | `_t` | Date | `_d` |
| Object | `_ob` | Time | `_h` |
| Integer | `_l` | Real | `_r` |
| Boolean | `_b` | Blob | `_bl` |
| Variant | `_v` | Picture | `_px` |
| Collection | `_co` | Pointer | `_pt` |
| `4D.File` | `_fi` | `4D.Folder` | `_fl` |
| ORDA entity selection | `_es` | ORDA entity | `_en` |

- Loop counters: `$counter_l`, then `$counter2_l`, `$counter3_l` when nested.
- For a type not listed here, ask before inventing a suffix.

## Code style

- `#DECLARE` for parameters and return type; `var` declarations at the top.
- Keep the `//%attributes = {}` first line.
- Method names use underscores, not spaces.
- Comments in English.

## New method layout

```4d
//%attributes = {}
#DECLARE($table_pt : Pointer; $form_t : Text)

If (False)
	XX_Method_Name  // ($table_pt : Pointer; $form_t : Text)
End if

// What the method does.

var $count_l : Integer
```

## Working rules

- When renaming variables, change names only, not logic.
- Do not change method names or signatures unless asked.
- After a change, say what was changed and whether it was run in 4D.

## 4D documentation

Check these before relying on memory for a command, class member or syntax.

- Docs: https://developer.4d.com/docs/
- Language reference: https://developer.4d.com/docs/Concepts/quick-tour
- Commands (v21): https://developer.4d.com/docs/21/category/commands
- Class API reference (v21): https://developer.4d.com/docs/21/category/class-API-reference
````

### 7.3 Optional: a read-only code reviewer

Create `.claude/agents/4d-reviewer.md`, then ask *"Use the 4d-reviewer on my changes"*:

```markdown
---
name: 4d-reviewer
description: Read-only reviewer for 4D code. Use after changing .4dm methods or classes.
tools: Read, Grep, Glob, Bash
---

You review 4D code and never edit files. Unless files are named, review `git diff`.

Check:
1. The rules in CONVENTIONS.md and CLAUDE.md.
2. Correctness: missing Try/Catch around file, network and JSON work; unguarded Null;
   4D's left-to-right operator evaluation; case-insensitive text comparison and `@`.
3. Security: hardcoded credentials; query() strings built by concatenation instead of
   placeholders; web or REST entry points without access checks.
4. Syntax, with tools/4dlsp if present.

Output one line per finding: `path:line: [high|medium|low] problem. Suggested fix.`
End by saying what was reviewed and whether it was run in 4D.
```

---

## 8. The `Documentation` folder

4D already uses `Documentation/` for its own documentation of your objects, in sub-folders such as `Methods/`, `Forms/`, `Classes/` and `TableForms/`. Leave those to 4D.

Put your own documents in **one folder named after your project**, so they never mix with 4D's:

```text
Documentation/
├── Classes/            (4D)
├── Forms/              (4D)
├── Methods/            (4D)
├── TableForms/         (4D)
└── <ProjectName>/
    ├── Database_Organization.md    tables, relations, main rules
    ├── Agents/                     setup notes and task status for Claude
    ├── Postman/                    API collections
    └── <IntegrationName>/          one folder per external system
        ├── <IntegrationName>_Integration.md
        └── sample files (XML, JSON, CSV, WSDL)
```

- `Agents/`: ask Claude to write down what was done, what is left and how to re-run checks. A new session can then continue from the file.
- One folder per external system (payment provider, accounting system, HR system, ...).
- **Sample files often contain real personal or financial data.** Anonymise them before committing, and never store tokens or passwords in a Postman collection.

### 8.1 `Database_Organization.md` (create this one)

Create `Documentation/<ProjectName>/Database_Organization.md` and put in it everything you know about the database itself.

The structure file (`catalog.4DCatalog`) gives Claude the tables, fields and relations. It does not say what they **mean**, which field to trust, or which rule applies. Write that down here.

**What you can write:**

| Topic | Example |
|---|---|
| Purpose of the application | What the company does and who uses the database |
| Vocabulary | "A *customer* is a record of `[Companies]` or of `[Members]`" |
| Main tables | One line per table: what a record represents |
| Relations | Link field, target field, ORDA relation names in both directions |
| Keys and identifiers | Primary keys; numbers with a meaning (prefixes, sequences) |
| Confusing fields | Difference between `Name`, `Legal_Name` and `Display_Name` |
| Calculated or maintained fields | Who fills them (trigger, method, user) and when |
| Status values and codes | The allowed values and what each one means |
| Business rules | How a total, a tax, a commission or a due date is calculated |
| Life cycle | What happens from a quote to an order, an invoice and a payment |
| External identifiers | Fields holding the ID of another system, and whether they are unique |
| History and traps | Unused fields and tables, old data that does not follow today's rules |
| One-time methods | Data-fix methods already run that must never be run again |

**Example** (invented, an equipment rental company):

```markdown
# Database organization

## Purpose

Rental of audio and video equipment to companies and individuals.

## Customers

A customer is a record of `[Companies]` or of `[Persons]`, never both.

## Rentals

| Table | Content | Link field | Points to | ORDA relations |
|---|---|---|---|---|
| `[Rentals]` | One contract | `Company_ID` | `[Companies]ID` | `company` / `rentals` |
| `[Rental_Lines]` | One item on a contract | `Rental_ID` | `[Rentals]ID` | `rental` / `lines` |

## Rental numbers

`[Rentals]Number` starts with a letter:

| Letter | Meaning |
|---|---|
| R | Normal rental |
| Q | Quote, not yet accepted |

## Rules

- A day started is a day billed.
- `[Rentals]Total` is calculated by a method. Never edit it by hand.
- `[Items]Old_Code` is no longer used. Use `[Items]Serial_Number`.

## Traps

- Rentals before 2020 have no `[Rental_Lines]`.
- Several `[Companies]` can share the same `Accounting_ID`.
```

**Tips**

- Start small and add to it each time you explain something to Claude.
- Ask Claude: *"Read the structure and some methods, and draft `Database_Organization.md`. Mark what you are not sure about."* Then correct it: only you know the business rules.
- Do not copy real customer data or passwords into this file.
- Add this line to `CLAUDE.md`, so Claude knows the file exists:

```markdown
Before working on data, read Documentation/<ProjectName>/Database_Organization.md. Keep it up to date.
```

---

## 9. Secrets and the `.env` file

### What `.env` is for

A `.env` file is a small text file at the root of the project that holds the values you must **not** write in your code: passwords, API keys, tokens, and settings that differ between your test and production environments. Your methods read the values from this file, so the code can be committed and shared while the secrets stay on your computer. Changing a key or switching from test to production then means editing one file, not your methods.

4D does not load this file by itself: you need a method that reads it. You can ask Claude: *"Write a method that reads a value from the `.env` file at the database root."*

### Format and examples

One `KEY=value` per line, with no spaces around `=`. Lines starting with `#` are comments. All values below are invented; keep only the keys your project needs.

```ini
# Environment
APP_ENV=test

# REST API of an external service
API_BASE_URL=https://sandbox.example.com/api
API_KEY=replace-with-your-key

# OAuth sign-in to an external system
OAUTH_CLIENT_ID=replace-with-client-id
OAUTH_CLIENT_SECRET=replace-with-client-secret
OAUTH_REFRESH_TOKEN=replace-with-refresh-token

# Outgoing email
SMTP_HOST=smtp.example.com
SMTP_PORT=587
SMTP_USER=notifications@example.com
SMTP_PASSWORD=replace-with-password

# File transfer
SFTP_HOST=sftp.example.com
SFTP_USER=my-user
SFTP_PASSWORD=replace-with-password

# AI provider, if your application calls one
ANTHROPIC_API_KEY=replace-with-your-key
```

### Rules

- `.env` is listed in `.gitignore` (section 10). Check with `git status` that it does not appear.
- Commit a `.env.example` file with the same keys and **empty** values, so another developer knows what to fill in.
- Each computer (yours, a colleague's, the server) has its own `.env`. Keep a copy of the real values in a password manager.
- Do not paste secrets into the chat with Claude. The `deny` rule in section 5 stops Claude from reading the file with its file tool; it does not cover every terminal command.
- If a secret was committed by mistake, change it at the provider. Deleting it in a later commit does not remove it from the history.

---

## 10. Git

### How it works

Git keeps the history of your files. There are three places:

```text
your files  --git add-->  staging area  --git commit-->  local history  --git push-->  GitHub
                                                               <--git pull--
```

- A **commit** is a saved snapshot with a message. You can always go back to it.
- A **branch** is a separate line of work. The main one is usually `main`.
- A **remote** is a copy elsewhere, for example on GitHub.
- A commit stays on your computer until you **push** it.

### First commands

One time on your computer:

```sh
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

One time in your project. **Close 4D first, and keep a normal backup of the project and data.**

```sh
cd "<project-folder>"
git init -b main          # already done if you followed section 6
```

Create `.gitignore` **before the first commit**:

```gitignore
# 4D data, logs and derived files
[dD][aA][tT][aA]/
Logs/
DerivedData/
Libraries/
userPreferences.*/
# Project/Trash

# System files
.DS_Store
ehthumbs.db
Thumbs.db

# Tools and components downloaded locally
/tools/4dcatalog/
/tools/4dform/
/tools/4dlsp/
/tools/4dlang/
/tools/4dcli/
/Components/

# Secrets and personal settings
/.env
/.claude/settings.local.json

# Add your own: compiled output, backups, test instances
/Compiled Database/
```

Then:

```sh
git status                 # read the list: no data, no passwords, no large files
git add .
git status
git commit -m "First commit"
```

**Git does not back up your data.** The `Data` folder is excluded on purpose, so keep your 4D backups.

### Every day

```sh
git pull                        # get others' changes (when you have a remote)
git status                      # what changed
git diff                        # see the changes
git add <files>
git commit -m "Short message saying why"
git push
```

### Useful later

| Command | Effect |
|---|---|
| `git log --oneline` | History |
| `git switch -c my-feature` | New branch and move to it |
| `git switch main` | Go back to the main branch |
| `git merge my-feature` | Bring a branch into the current one |
| `git restore <file>` | **Discards** the uncommitted changes in a file |
| `git revert <commit>` | New commit that cancels an older one |
| `git clone --recurse-submodules <url>` | Copy a repository with its skills |
| `git submodule update --init` | Fetch the skills after a plain clone |

On Windows, run `git config --global core.symlinks true` before cloning so the skills link works.

Good habit: commit before asking Claude for a large change. You can then review it with `git diff` and undo it if needed.

---

## 11. Create a private GitHub repository (recommended)

A GitHub repository gives you an off-site copy of your code, a history you can browse, and a way to work with others.

**The repository must be private.** The code, the database structure and the documentation describe your business, and may contain personal data or a secret committed by mistake. A public repository can be read and copied by anyone. Always check that the visibility is **Private** before the first push.

1. Create a free account at <https://github.com> if needed.
2. Sign in from the terminal:

```sh
gh auth login
```

3. Create the repository from your project folder and push:

```sh
gh repo create <ProjectName> --private --source=. --remote=origin --push
```

Without `gh`: create an empty private repository on github.com (no README, no `.gitignore`), then:

```sh
git remote add origin https://github.com/<your-account>/<ProjectName>.git
git branch -M main
git push -u origin main
```

Or simply ask Claude: *"Create a private GitHub repository for this project."* Before the push, have it confirm that no password, key or data file is included.

To check the visibility afterwards (the answer must be `PRIVATE`):

```sh
gh repo view --json visibility
```

---

## 12. Final check

- [ ] Full 4D version written down (like `21.0 build 21.100362`) and copied into `CLAUDE.md`
- [ ] Project is in project mode and opens in 4D
- [ ] `"tokenizedText": false` is in the `.4DProject` file, and `.4dm` files contain no tokens
- [ ] VS Code is opened with `<ProjectName>.code-workspace`
- [ ] VS Code shows 4D colouring and completion on a `.4dm` file
- [ ] `tool4d.version` matches your 4D
- [ ] Claude Code is signed in
- [ ] *"Which 4D skills do you have?"* lists the skills
- [ ] `CONVENTIONS.md` and `CLAUDE.md` exist
- [ ] *"What are your coding conventions for this project?"* gets your rules back
- [ ] `git status` is clean and shows no data or secrets
- [ ] The GitHub repository exists, is **private** and is up to date
- [ ] `Documentation/<ProjectName>/` is created
- [ ] `Documentation/<ProjectName>/Database_Organization.md` exists and has been reviewed

---

## 13. Links

**4D documentation**

- Documentation home: <https://developer.4d.com/docs/>
- Language reference: <https://developer.4d.com/docs/Concepts/quick-tour>
- Commands (v21): <https://developer.4d.com/docs/21/category/commands>
- Class API reference (v21): <https://developer.4d.com/docs/21/category/class-API-reference>
- Release notes: <https://developer.4d.com/docs/Notes/updates>
- Creating a project: <https://developer.4d.com/docs/GettingStarted/creating>
- Project architecture: <https://developer.4d.com/docs/Project/architecture>
- Command line and tool4d: <https://developer.4d.com/docs/Admin/cli>
- 4D AIKit: <https://developer.4d.com/docs/aikit/overview>

The unversioned pages (`/docs/...` without `21`) may describe a newer release than yours. Use the version selector.

**AI coding with 4D**

- 4D blog, "AI Coding with 4D and VS Code": <https://blog.4d.com/ai-coding-with-4d-and-vs-code-a-practical-guide/> (written for GitHub Copilot; the ideas apply to Claude)
- Opening 4D code in VS Code: <https://blog.4d.com/seamlessly-open-4d-code-from-4d-into-vs-code/>
- 4D skills: <https://github.com/miyako/skills>
- Mathieu Ferry's 4D instructions for Copilot (optional reading): <https://github.com/mathieu-ferry/4D-github-instructions>
- Kirk Brooks' AI project templates for 4D (optional reading): <https://github.com/KirkBrooks/AI_Project_Templates>

**Claude Code**

- Setup: <https://code.claude.com/docs/en/setup>
- VS Code: <https://code.claude.com/docs/en/ide-integrations>
- `CLAUDE.md`: <https://code.claude.com/docs/en/memory>
- Skills: <https://code.claude.com/docs/en/skills>

---

## 14. About this guide

Created and maintained by Christophe Flament, a long-time 4D developer and computer consultant at [Ponga Consulting, Inc](https://pongaconsulting.com) in New York. Email: <christophe.flament@pongaconsulting.com>

This document is free to use, free of charge, and is released as-is. The authors make no representation or guarantee about the accuracy, completeness or reliability of the results produced by following it, and accept no responsibility for them. You use it at your own risk, and you are responsible for testing and verifying the results before relying on them.

It was written with the help of AI, and AI can make mistakes: check every command, setting and link against the official documentation, and keep a backup of your project before you change anything.
