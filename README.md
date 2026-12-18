<p align="center">
  <img src="assets/banner.svg" alt="" width="900">
</p>

<h1 align="center">Arabic Content Master</h1>

<p align="center"><strong>Write, edit, localize, and audit Arabic digital content with an AI agent.</strong></p>
<p align="center" lang="ar" dir="rtl">مهارة لكتابة المحتوى العربي الرقمي وتحريره وتوطينه وتدقيقه.</p>

<p align="center">
  <a href="#claude-code"><strong>Claude Code</strong></a> ·
  <a href="#openai-codex"><strong>Codex</strong></a> ·
  <a href="#try-it">Try it</a> ·
  <a href="skills/arabic-content-master/SKILL.md">Read the skill</a> ·
  <a href="skills/arabic-content-master/examples/acceptance-tests.md">Acceptance cases</a>
</p>

Arabic Content Master is a set of Markdown-only [Agent Skills](https://agentskills.io/specification) for Arabic UX copy, translation, e-commerce, SEO, and editorial review. Both skills default to Modern Standard Arabic and follow the brief when you ask for a specific dialect, such as Moroccan Darija. The skills have no scripts or runtime dependencies.

| Skill | Use it for |
| --- | --- |
| [Arabic Content Master](skills/arabic-content-master/SKILL.md) | Writing, editing, and adapting Arabic digital content for interfaces, the web, marketing, and social media |
| [Arabic Translation Rules](skills/arabic-translation-rules/SKILL.md) | Translating into Arabic or comparing a translation with its source, including terminology, offers, document references, and placeholders |

Each folder under [`skills/`](skills/) is self-contained. The Claude Code plugin bundles both. You can install either folder on its own in clients that read Agent Skills.

## Try it

> Use Arabic Content Master. Write an Arabic checkout message for a timed-out payment. The payment status is unknown, and customers can open their order page. Include a button label.

**Example output**

<blockquote lang="ar" dir="rtl">
  لم نتأكد من نتيجة الدفع. تحقّق من حالة طلبك قبل إعادة الدفع.<br>
  <strong>عرض حالة الطلب</strong>
</blockquote>

The message keeps the payment status uncertain and gives customers one concrete next step. See the [manual acceptance cases](skills/arabic-content-master/examples/acceptance-tests.md) for examples involving stock, shipping, brand glossaries, RTL, Arabic plurals, and video captions.

## What it covers

| Guide | Use it for |
| --- | --- |
| [UX microcopy](skills/arabic-content-master/references/ux-microcopy.md) | Buttons, forms, payment states, errors, empty states, and notifications |
| [Arabic language](skills/arabic-content-master/references/arabic-language.md) | Register, dialect, glossary decisions, dates, numbers, and editorial style |
| [Accessibility and localization](skills/arabic-content-master/references/accessibility-localization.md) | RTL, plurals, alt text, accessible names, and form labels and errors |
| [Web and SEO](skills/arabic-content-master/references/web-seo.md) | Page copy, headings, title tags, and meta descriptions |
| [Marketing](skills/arabic-content-master/references/marketing.md) | Landing pages, offers, e-commerce product copy, and claims tied to evidence |
| [Social and video](skills/arabic-content-master/references/social-video.md) | Posts, scripts, on-screen text, captions, educational content, and narratives |
| [Quality and verification](skills/arabic-content-master/references/quality-verification.md) | Source attribution, conflicting facts, and editorial QA |
| [Arabic do-and-don’t examples](skills/arabic-content-master/references/do-and-dont.md) | Paired Arabic examples for interface writing, localization, editorial review, web content, and marketing |
| [Source example library](skills/arabic-content-master/references/source-examples/README.md) | Five complete Arabic Content Style Guide chapters with all 72 marked example groups and the original glossary |

[`SKILL.md`](skills/arabic-content-master/SKILL.md) routes each request to the relevant guides and defines seven quality gates covering facts, fidelity, language, consistency, fit, accessibility, and final review.

The five reproduced chapters carry their [upstream MIT notice](skills/arabic-content-master/references/source-examples/LICENSE.md). The [source coverage index](skills/arabic-content-master/references/source-examples/coverage.md) identifies what the skill adapted from the other supplied references.

## Supported agents

| Agent | How it gets the skill | Invoke it |
| --- | --- | --- |
| **Claude Code** | Plugin from this repository's marketplace, or a standalone skill folder | `/arabic-content-master:arabic-content-master` (plugin) or `/arabic-content-master` (standalone), or describe an Arabic content task |
| **OpenAI Codex** | Skill folder in `.agents/skills/` (project) or `~/.agents/skills/` (user) | `$arabic-content-master`, the `/skills` picker, or describe an Arabic content task |
| **Claude apps** | ZIP upload in **Customize → Skills** | Describe an Arabic content task |
| **Gemini CLI and others** | Any client that reads Agent Skills folders | Depends on the client |

## Claude Code

The repository is a Claude Code plugin marketplace. Run these commands inside Claude Code:

```text
/plugin marketplace add mmouahidi/arabic-content-master
/plugin install arabic-content-master@arabic-content-master
```

Run `/reload-plugins` or restart Claude Code if the skill does not appear. The same steps from a terminal:

```sh
claude plugin marketplace add mmouahidi/arabic-content-master
claude plugin install arabic-content-master@arabic-content-master                  # user scope (default)
claude plugin install arabic-content-master@arabic-content-master --scope project  # share with a project
```

Claude Code namespaces plugin skills. Use `/arabic-content-master:arabic-content-master` for content and `/arabic-content-master:arabic-translation-rules` for translation. Claude can also load a skill when a request matches its description.

**Standalone skill (no plugin).** To copy only the skill folder into `~/.claude/skills/` or a project's `.claude/skills/`, use the [install scripts](#install-scripts) with `--agent claude` (`-Agent claude` on Windows). The command is then `/arabic-content-master`. Do not install both the plugin and the standalone copy, or Claude Code lists the skill twice.

## OpenAI Codex

Codex loads skills from `.agents/skills/` folders between your working directory and the repository root (project level) and from `~/.agents/skills/` (user level). Each install below copies the skill folder into one of those places.

**User level, macOS and Linux**

```sh
curl -fsSL https://raw.githubusercontent.com/mmouahidi/arabic-content-master/main/scripts/install.sh | bash
```

**Project level, macOS and Linux.** Run it from the root of the project where you use Codex:

```sh
curl -fsSL https://raw.githubusercontent.com/mmouahidi/arabic-content-master/main/scripts/install.sh | bash -s -- --scope project
```

**Windows (PowerShell)**

```powershell
git clone https://github.com/mmouahidi/arabic-content-master.git
powershell -ExecutionPolicy Bypass -File .\arabic-content-master\scripts\install.ps1                                         # user level
powershell -ExecutionPolicy Bypass -File .\arabic-content-master\scripts\install.ps1 -Scope project -ProjectDir C:\path\to\project  # project level
```

**From inside Codex.** You can also ask the bundled skill installer to fetch the folder:

```text
$skill-installer install https://github.com/mmouahidi/arabic-content-master/tree/main/skills/arabic-content-master
```

**Manually.** Copy [`skills/arabic-content-master/`](skills/arabic-content-master/) to `~/.agents/skills/arabic-content-master/` or `<project>/.agents/skills/arabic-content-master/`.

Restart Codex if the skill does not appear. Invoke it explicitly with `$arabic-content-master` or through `/skills`, or let Codex pick it when a task matches the description. For a project install, commit `.agents/skills/arabic-content-master/` so your team gets the skill too.

### Install Arabic Translation Rules on its own

Copy [`skills/arabic-translation-rules/`](skills/arabic-translation-rules/) into `.agents/skills/` for Codex or `.claude/skills/` for standalone Claude Code, using the same project or user locations described above. Invoke `$arabic-translation-rules` in Codex or `/arabic-translation-rules` in standalone Claude Code. For Gemini CLI, use `gemini skills install https://github.com/mmouahidi/arabic-content-master.git --path skills/arabic-translation-rules`. See the [translation acceptance cases](skills/arabic-translation-rules/examples/acceptance-tests.md) for sample requests.

## Other clients

| Client | Setup |
| --- | --- |
| **Claude apps** | Download [`arabic-content-master.zip`](https://github.com/mmouahidi/arabic-content-master/releases/latest/download/arabic-content-master.zip). In **Customize → Skills**, choose **+ Create skill → Upload a skill** and enable it. [Claude setup guide](https://support.claude.com/en/articles/12512180-use-skills-in-claude) |
| **Gemini CLI** | `gemini skills install https://github.com/mmouahidi/arabic-content-master.git --path skills/arabic-content-master`. Append `--scope workspace` for a project install. [Gemini CLI skill setup](https://geminicli.com/docs/cli/skills/) |
| **Other chat clients** | Attach [`SKILL.md`](skills/arabic-content-master/SKILL.md) and the relevant files from [`references/`](skills/arabic-content-master/references/), then ask the model to apply the skill to your brief. |

## Install scripts

[`scripts/install.sh`](scripts/install.sh) (macOS, Linux, Git Bash) and [`scripts/install.ps1`](scripts/install.ps1) (Windows PowerShell 5.1 and PowerShell 7) copy the `arabic-content-master` skill folder for Codex or Claude Code.

| Option (Bash / PowerShell) | Values | Default |
| --- | --- | --- |
| `--agent` / `-Agent` | `codex` → `.agents/skills/`, `claude` → `.claude/skills/` | `codex` |
| `--scope` / `-Scope` | `user` (home folder) or `project` | `user` |
| `--project-dir` / `-ProjectDir` | Project root for `project` scope | Current folder |
| `--ref` / `-Ref` | Branch or tag to download | Local clone, else `main` |
| `--force` / `-Force` | Replace an install that differs | Off |

The scripts:

- Use the skill folder next to the script when you run them from a clone. Otherwise they download the repository with `git`, and stop with instructions if `git` is missing.
- Do nothing if the installed folder is already identical.
- Refuse to touch an installed folder that differs (local edits or another version) unless you pass `--force`. With `--force`, they first move the old folder to `.agents/skill-backups/` or `.claude/skill-backups/`, outside the skills directory, so the agent does not load two copies.

## Updating

| Install | Update |
| --- | --- |
| Claude Code plugin | `/plugin marketplace update arabic-content-master`, then `claude plugin update arabic-content-master@arabic-content-master`, then `/reload-plugins` |
| Script or manual copy | Run the install script again with `--force` (`-Force`). Your previous folder is kept in `skill-backups/`. |

## Uninstalling

| Install | Remove |
| --- | --- |
| Claude Code plugin | `/plugin uninstall arabic-content-master@arabic-content-master`, then optionally `/plugin marketplace remove arabic-content-master` |
| Codex | Delete `~/.agents/skills/arabic-content-master/` or `<project>/.agents/skills/arabic-content-master/` |
| Claude Code standalone | Delete `~/.claude/skills/arabic-content-master/` or `<project>/.claude/skills/arabic-content-master/` |

## Repository layout

```text
skills/                               Canonical skill folders
├── arabic-content-master/            Digital content, channel guides, and acceptance cases
└── arabic-translation-rules/         Translation workflow and acceptance cases
.claude-plugin/marketplace.json       Claude Code marketplace catalog
plugins/arabic-content-master/        Claude Code plugin
├── .claude-plugin/plugin.json
└── skills/                           Generated copy of the skill folders
scripts/
├── install.sh, install.ps1           Codex and Claude Code skill installers
└── check.py                          Validation and plugin sync
```

A plugin installed from a Git marketplace can only use files inside its own folder, and Git symlinks are unreliable on Windows. The plugin ships a copy of `skills/` generated by `scripts/check.py --sync`. Validation fails when the copy drifts.

## Contributing

1. Edit the canonical skill files in `skills/`. Refresh the plugin copy using the sync command below.
2. Run `python scripts/check.py --sync` (Python 3.8+, no packages needed). It refreshes the plugin copy, then checks the frontmatter against the Agent Skills spec, every relative link, the plugin manifests, and the copy.
3. For changes to skill behavior, run the relevant [content cases](skills/arabic-content-master/examples/acceptance-tests.md) or [translation cases](skills/arabic-translation-rules/examples/acceptance-tests.md) in a fresh session and compare the output with the expected behavior.
4. For a release, raise `version` in both `.claude-plugin/marketplace.json` and `plugins/arabic-content-master/.claude-plugin/plugin.json`. Claude Code only delivers an update when the version changes. Update `metadata.version` in `SKILL.md` when the skill content changes.
5. Optional checks: `claude plugin validate .` and `claude plugin validate ./plugins/arabic-content-master` (Claude Code), and `skills-ref validate skills/arabic-content-master` ([Agent Skills reference validator](https://github.com/agentskills/agentskills/tree/main/skills-ref); on Windows set `PYTHONUTF8=1` first).

If you run into an issue, include the prompt, the agent and model, the output you received, and the behavior you expected. For language feedback, include the intended audience and register.

## License

Arabic Content Master by mmouahidi is licensed under [Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)](LICENSE). You may use, share, and adapt it for non-commercial purposes with attribution. For commercial use, contact the author.
