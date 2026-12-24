# claude-toolkit

Skills for problem sovling, software engineering, slide creation, agent development, quality of life and more. Also available at https://www.skills.sh/dwmkerr/claude-toolkit.

## Quickstart

Install using `npx`:

```bash
npx skills add dwmkerr/claude-toolkit                        # all skills
npx skills add dwmkerr/claude-toolkit --skill solve-problem  # a single skill
```

Now open your coding agent and try it out, eg:

> ```Use the problem solving skill to work out why my dashboard is failing```

> ```Use the slides skill to create a conference presentation style slide on agentic engineering```

The maintained slides skill now has [its own repository](https://github.com/dwmkerr/slides). Install it separately with `npx skills add dwmkerr/slides`.

Note that the `npx skills` installation method installs all skills. Use `--skill <name>` to pick only what you want. All of the skills are listed below.

## Skills

A quick summary of everything in the toolkit, grouped by what it's for (most broadly useful first). 29 in total - 22 skills, 6 commands, and 1 agent.

| Name | Plugin | What it does |
|------|--------|-------------|
| **Problem solving & research** | | |
| [solve-problem](#solve-problem) | toolkit | Diagnose problems with an evidence-first method |
| [research](#research) | toolkit | Research technical options across the web and GitHub repos |
| [researcher](#researcher) | toolkit | Agent - searches the web and clones repos to gather evidence |
| **Slides & presentations** | | |
| [slides](https://github.com/dwmkerr/slides) | standalone | Create, present, and collaboratively edit hand-built HTML slide decks |
| **Agent use** | | |
| [learn-and-improve](#learn-and-improve) | toolkit | Review a session and improve skills, config, and settings for next time |
| [/toolkit:agent-history](#toolkitagent-history) | toolkit | Command - list the agents spawned in a session |
| [/toolkit:skill-history](#toolkitskill-history) | toolkit | Command - show which skills were invoked, to spot missed ones |
| [/toolkit:vfast](#toolkitvfast-and-toolkitvvfast) | toolkit | Command - run a request at medium effort |
| [/toolkit:vvfast](#toolkitvfast-and-toolkitvvfast) | toolkit | Command - run a request at low effort |
| **Software engineering** | | |
| [shell-script-development](#shell-script-development) | toolkit | Write bash scripts with safe options and color output |
| [editable-html](#editable-html) | toolkit | Edit page copy in the browser while the agent applies it to source |
| [makefile-development](#makefile-development) | toolkit | Create self-documenting Makefiles with consistent conventions |
| [release-please-development](#release-please-development) | toolkit | Set up automated versioning and changelogs |
| [drawio-diagram](#drawio-diagram) | dwmkerr | Generate draw.io architecture diagrams with a consistent style |
| [project-setup](#project-setup) | dwmkerr | Create a new GitHub repo with standard configuration |
| [/toolkit:ghpr](#toolkitghpr) | toolkit | Command - open or create a PR for the current branch |
| **Building for Claude Code** | | |
| [claude-code-skill-development](#claude-code-skill-development) | toolkit | Build SKILL.md files with progressive disclosure |
| [agent-development](#agent-development) | toolkit | Create Claude Code agents with correct frontmatter and conventions |
| [claude-code-slash-commands](#claude-code-slash-commands) | toolkit | Create custom slash commands with frontmatter and arguments |
| [claude-code-hook-development](#claude-code-hook-development) | toolkit | Write hooks that run before or after events |
| [claude-code-plugin-development](#claude-code-plugin-development) | toolkit | Bundle commands, agents, skills, and hooks into a plugin |
| [claude-code-statusline-development](#claude-code-statusline-development) | toolkit | Build a custom statusline for git, context, and cost |
| [claude-code-memory-and-rules](#claude-code-memory-and-rules) | toolkit | Set up CLAUDE.md, rules, and auto memory |
| [claude-code-agent-teams](#claude-code-agent-teams) | toolkit | Coordinate multiple Claude Code instances as a team |
| [anthropic-evaluations](#anthropic-evaluations) | toolkit | Build evaluation suites and graders for coding agents |
| **Personal workflow** | | |
| [my-repos](#my-repos) | dwmkerr | Locate and work with dwmkerr's repositories |
| [pdf-sign](#pdf-sign) | dwmkerr | Sign PDF forms with a signature image - checkboxes, dates, and fields |
| [rotating-github-oauth-secrets](#rotating-github-oauth-secrets) | dwmkerr | Rotate Claude Code OAuth secrets across existing GitHub repositories |
| [/dwmkerr:next](#dwmkerrnext) | dwmkerr | Command - suggest what to work on next, or wrap up a session |

## The `toolkit` Plugin

This plugin is general purpose and should be useful for anyone.

### Commands

#### `/toolkit:agent-history`

> What agents have been spawned?

- Searches session log for agent spawns
- Shows timestamp, agent name, and task

#### `/toolkit:vfast` and `/toolkit:vvfast`

> /toolkit:vvfast check open bugs

- `vfast` runs the request at medium effort, `vvfast` at low effort, via `effort:` frontmatter
- Stays on the session model so the prompt cache stays warm; switching models re-reads the whole context, which is slow in long sessions
- Use for quick lookups, triage, and simple edits
- For full Opus quality with faster output, use the built-in `/fast` (fast mode) instead

#### `/toolkit:ghpr`

> Open or create a pull request for my current branch

- Opens existing PR in browser if one exists
- Creates new PR with confirmation if none exists
- Infers PR type from branch name (`feat/`, `fix/`, `chore/`, etc.)
- Checks for relevant project skills for conventions

Example, when no PR exists:

![Screenshot of ghpr when the PR doesn't exist](./docs/ghpr/ghpr-doesnt-exist.png)

And when it does. The browser opens automatically:

![Screenshot of ghpr when the PR exists](./docs/ghpr/ghpr-exists.png)

#### `/toolkit:skill-history`

This is useful for troubleshooting whether Claude has actually invoked or missed skills, and in response to what queries.

![Screenshot of Skill History](./docs/examples/skill-history/skill-history.png)

See [skill history examples](./docs/examples/skill-history).

### Skills

#### `agent-development`

> Create an agent for code review

- Creates agent markdown with YAML frontmatter
- Applies color conventions (blue=plan, green=create, etc.)
- Configures tools and permissions

#### `anthropic-evaluations`

> Create an evaluation suite for my coding agent

- Defines grader types (code-based, model-based, human)
- Patterns for coding, conversational, research, and computer use agents
- YAML templates for eval tasks
- Roadmap for building evals from scratch

#### `claude-code-agent-teams`

> Create an agent team to review this PR from three different angles

- Coordinates multiple Claude Code instances as a team with shared tasks and messaging
- Covers team creation, display modes (in-process vs split panes), task assignment, and cleanup
- Includes decision guide for agent teams vs subagents
- Best practices for team sizing, task sizing, and avoiding file conflicts

#### `claude-code-hook-development`

> Create a hook that runs tests before git push and requires explicit
> confirmation before pushing to remote.

- Creates shell scripts in `.claude/hooks/`
- Configures hook events in `.claude/settings.json`
- Supports blocking (exit 2) and non-blocking hooks

Example output

![Screenshot of a pre-push hook](./docs/claude-code-hook-development/push-confirmation-required.png)

See [github.com/dwmkerr/effective-shell](https://github.com/dwmkerr/effective-shell) for some real-world examples (or most of my recently edited open source projects).

#### `claude-code-memory-and-rules`

> Set up CLAUDE.md and rules for my project

- Configures CLAUDE.md files, `.claude/rules/`, and auto memory
- Guides scope selection (user, project, local, org)
- Supports path-scoped rules for file-type-specific conventions
- Covers imports, bootstrapping with `/init`, and the `/memory` command
- Includes rules vs hooks decision guide

#### `claude-code-plugin-development`

> Create a plugin that bundles my hooks and commands

- Creates plugin structure with `.claude-plugin/plugin.json`
- Bundles commands, agents, skills, hooks, MCP/LSP servers
- CLI commands for install, enable, disable, update
- Debugging guide with `claude --debug`

#### `claude-code-skill-development`

> Create a skill for TypeScript development

- Creates `SKILL.md` with frontmatter
- Organizes references in subdirectories
- Follows progressive disclosure pattern
- Incorporates best practices from [The Complete Guide to Building Skills for Claude](https://resources.anthropic.com/hubfs/The-Complete-Guide-to-Building-Skill-for-Claude.pdf) — covering skill categories, reusable patterns, testing strategies, and troubleshooting

#### `claude-code-slash-commands`

> Create a slash command for generating changelogs

- Creates command markdown in `.claude/commands/`
- Configures frontmatter (allowed-tools, argument-hint)
- Supports `$ARGUMENTS` and positional `$1`, `$2` params

#### `claude-code-statusline-development`

> Create a custom statusline showing git branch and context usage

- Creates shell scripts for `statusLine` in `.claude/settings.json`
- Provides JSON schema reference for session data
- Examples for git info, context percentage, cost tracking

After running this example, you'll have a statusline similar to the below:

![Example of statusline output](./docs/statusline/gitinfocontext-statusline-screenshot.png)

#### `editable-html`

> Make the html editable so I can fix the copy

- Press `e` on the page, click any text and type; each edit is queued to `edits.jsonl`
- The agent watches the queue and applies the change to the real source, including templates and generated files
- Static mode serves any HTML file with the overlay injected; app mode adds a dev-only API route
- Localhost only, and the overlay never ships with the page

#### `learn-and-improve`

> That skill kept asking for permissions — fix my setup so it doesn't happen again

- Analyzes conversation history for friction (permission prompts, missed skills, agent failures)
- Searches settings, CLAUDE.md, plugins, hooks, and MCP config
- Proposes targeted fixes at the right scope (user, project, or local)
- Proactively suggests permanently allowing safe read-only commands observed in the session (e.g., `ls`, `gh pr view`, `git log`) at user level
- Supports permission rules, CLAUDE.md entries, skill/agent tweaks, hook config, and plugin PRs
- **Self-improving** — every verified fix is recorded back into the skill as an example, so it gets better at diagnosing similar problems over time. Fork the plugin to accumulate your own improvement history

#### `makefile-development`

> Create a Makefile for my project

- Self-documenting help target with colour-coded output
- Consistent conventions for `.PHONY`, target naming, and comments
- Script delegation pattern for complex logic

![Screenshot of make help output](./docs/makefile-development/make-help.png)

#### `release-please-development`

> Set up release-please for automated versioning

- Single package pattern for simple repos
- Multi-package pattern for monorepos with independent versions
- Configuration for Helm charts, npm packages, and more
- GitHub workflow with conditional jobs per package

#### `research`

> Use the research skill to investigate options for implementing OAuth in a Node.js app

- Searches web and clones GitHub repos
- Requires 2-3 sources before recommending
- Saves findings to `./scratch/research/`

**Tip:** "research" is a generic term — Claude may use built-in tools (Explore, WebFetch) instead of this skill. Be explicit: say "use the research skill" or "use the researcher agent" to ensure the structured research workflow is triggered.

#### `shell-script-development`

> Create a bash script for deployment

- Consistent shebang and safety options
- Color output conventions
- Status message patterns (success, error, warning)

#### `solve-problem`

> solve problem: the burnup chart doesn't render

- Methodical, evidence-first problem solving — resists jumping to the first plausible fix
- Six moves: understand intent, observe the problem first-hand, form multiple hypotheses, gather discriminating evidence, propose, verify the resolution
- Domain-neutral — works for code bugs, broken appliances, dropped sales, failing processes
- Shows its full working (problem, evidence, hypotheses, root cause, confidence) so you can debug the reasoning
- Invoke explicitly with "solve problem" or `/solve-problem`

### Agents

#### `researcher`

> Research how to implement terminal recording in an MCP server

- Searches web for documentation and repos
- Clones GitHub repos to `/tmp` for examination
- Presents options with pros/cons and sources

## The `dwmkerr` Plugin

Opinionated plugin with my personal workflows and conventions. You're welcome to use it or fork it, but it's built around how I work — paths, repo structure, tool preferences. If something looks useful, steal the pattern and adapt it.

```
/plugin install dwmkerr@claude-toolkit
```

### Commands

#### `/dwmkerr:next`

> What should I work on next?

- Surveys current branch, commits, working tree, tasks.md, ideas.md, and open GitHub issues
- Detects development frameworks (Obra Superpowers, OpenSpec) and includes active plan steps
- Presents up to 5 prioritized next actions with source tags
- With arguments like "done" or "finished", switches to wrap-up mode: summarizes session, offers to create PR, update tasks/ideas

### Skills

#### `drawio-diagram`

> Create a drawio architecture diagram of this system

- Generates `.drawio` files with consistent visual style (color-coded element types, orthogonal edges, legend)
- Element types: Container (blue), Capability (green), External (grey), Tech Preview (purple), Process (orange), Use Case (yellow), Outcome (dark green)
- Exports to PNG/SVG/PDF via draw.io CLI
- Self-contained HTML export for sharing without draw.io installed

<img src="./docs/drawio-diagram/reference-diagram.png" width="600" />

#### `my-repos`

> Check my repo effective-shell for the pipes chapter

- Locates repos in `~/repos/github/dwmkerr/` or `~/repos/github/mckinsey/`
- Checks local first, stashes changes if needed for branch switching
- Uses `gh` CLI to find remote repos if not local
- Clones missing repos to the standard location

#### `pdf-sign`

> Sign this claim form with my signature and today's date

- Overlays a signature image, ticks checkboxes, and fills date/name/phone fields
- Works on digital PDFs (text search) and scanned PDFs (OCR via tesseract)
- Asks where the signature image is - never assumes or stores a location
- Converts white-background signature scans to transparent PNG so underlying text stays visible
- Renders and visually verifies each page; always writes to a new file

#### `project-setup`

> Create a new project called config-validator

- Creates private GitHub repo with description
- Configures squash merges only, branch protection
- Enables GitHub Actions to create PRs
- Adds MIT license and basic README
- Keeps the repo root short so the README shows near the top on GitHub

This skill runs as a subagent (`context: fork`) as only the final output is needed for the current agent.

![Screenshot of the Project Setup skill](./docs/project-setup/project-setup-skill-screenshot.png)

#### `rotating-github-oauth-secrets`

> Rotate CLAUDE_CODE_OAUTH_TOKEN across my GitHub repos that already use it

- Audits all non-archived repositories owned by the selected GitHub account
- Updates only repositories where the exact Actions secret already exists
- Reads the replacement token from an environment variable, macOS Keychain, or hidden prompt
- Defaults to a read-only audit and requires explicit apply confirmation
- Never retrieves, logs, or passes secret values on the command line

#### [`slides`](https://github.com/dwmkerr/slides)

> Create a deck comparing three coding agent harnesses

The updated slides skill is now maintained independently at [github.com/dwmkerr/slides](https://github.com/dwmkerr/slides), so it can evolve separately from this toolkit. Install it directly:

```bash
npx skills add dwmkerr/slides
```

<a href="https://github.com/dwmkerr/slides"><img src="https://raw.githubusercontent.com/dwmkerr/slides/main/site/assets/hero.gif" alt="QuantumBlack-inspired, conference, and dwmkerr.com slide styles followed by browser edit mode" width="100%"></a>

- Dependency-free, hand-built HTML
- QuantumBlack-inspired, conference, and `dwmkerr.com` styles
- Arrow-key navigation, progressive reveals, fullscreen, notes, and teleprompter view
- Browser editing, comments, and live-save through the local slides server

The older bundled copy remains in this repository for existing plugin installations; the standalone repository is the maintained version.

## Developer Guide

### Claude Code Setup

To install specifically for Claude, as it was originally setup, add the marketplace and install:

```
/plugin marketplace add dwmkerr/claude-toolkit
/plugin install toolkit@claude-toolkit
```

If commands don't appear, use `/reload-plugins` or enable and restart:

```
/plugin enable toolkit@claude-toolkit

# Or bust the cache in a terminal if stuff's still not loading...
# rm -rf ~/.claude/plugins/cache
```

### Local Development

**Installing**

Clone and install from local source:

```bash
git clone https://github.com/dwmkerr/claude-toolkit.git
cd claude-toolkit

# Install at user level for claude code.
claude plugin marketplace add ./
claude plugin install toolkit@claude-toolkit
claude plugin install dwmkerr@claude-toolkit

# Install at user level for opencode (all skills; copies into ~/.agents/skills).
npx skills add ./ -g -a opencode
```

**Updating**

If you change the files, bump the version with `make bump`, then run `/reload-plugins`.

If you have issues, bust the cache and reinstall then re-open Claude.

```bash
make bump
rm -rf ~/.claude/plugins/cache/claude-toolkit && claude plugin install toolkit@claude-toolkit
```

To update OpenCode (`skills update` only refreshes remote sources, so for a local
clone just re-run the install — it overwrites the copied skills):

```bash
npx skills add ./ -g -a opencode -y
```

Uninstall with:

```bash
# Claude Code (uninstall the plugins, then drop the local marketplace).
claude plugin uninstall toolkit@claude-toolkit
claude plugin uninstall dwmkerr@claude-toolkit
claude plugin marketplace remove claude-toolkit

# OpenCode (one skill, or `npx skills manage` to pick interactively).
npx skills remove <skill> -g -y
```

## Further Reading

- [claude-code-showcase](https://github.com/ChrisWiles/claude-code-showcase) - Comprehensive showcase of Claude Code configuration patterns including skill evaluation hooks, GitHub Actions workflows, and ticket management integrations

## License

MIT
