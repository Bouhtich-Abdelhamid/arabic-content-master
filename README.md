<p align="center">
  <img src="assets/banner.svg" alt="" width="900">
</p>

<h1 align="center">Arabic Content Master</h1>

<p align="center"><strong>Write, edit, localize, and audit Arabic digital content with an AI agent.</strong></p>
<p align="center" lang="ar" dir="rtl">مهارة لكتابة المحتوى العربي الرقمي وتحريره وتوطينه وتدقيقه.</p>

<p align="center">
  <a href="#install"><strong>Install</strong></a> ·
  <a href="#try-it">Try it</a> ·
  <a href="SKILL.md">Read the skill</a> ·
  <a href="examples/acceptance-tests.md">Acceptance cases</a>
</p>

Arabic Content Master is a Markdown-only [Agent Skill](https://agentskills.io/) for Arabic UX copy, localization, e-commerce, SEO, and editorial review. It defaults to Modern Standard Arabic and follows the brief when you ask for a specific dialect, such as Moroccan Darija. The skill has no scripts or runtime dependencies.

## Try it

> Use Arabic Content Master. Write an Arabic checkout message for a timed-out payment. The payment status is unknown, and customers can open their order page. Include a button label.

**Example output**

<blockquote lang="ar" dir="rtl">
  لم نتأكد من نتيجة الدفع. تحقّق من حالة طلبك قبل إعادة الدفع.<br>
  <strong>عرض حالة الطلب</strong>
</blockquote>

The message keeps the payment status uncertain and gives customers one concrete next step. See the [manual acceptance cases](examples/acceptance-tests.md) for examples involving stock, shipping, brand glossaries, RTL, Arabic plurals, and video captions.

## Install

Keep `SKILL.md`, `references/`, and `examples/` together inside a folder named `arabic-content-master`.

| Client | Setup |
| --- | --- |
| **Claude** | Download [`arabic-content-master.zip`](https://github.com/mmouahidi/arabic-content-master/releases/latest/download/arabic-content-master.zip). In **Customize → Skills**, choose **+ Create skill → Upload a skill** and enable it. [Claude setup guide](https://support.claude.com/en/articles/12512180-use-skills-in-claude) |
| **Claude Code** | Place the skill folder in `~/.claude/skills/` for personal use or `.claude/skills/` in your project. Invoke it with `/arabic-content-master`. [Claude Code skill locations](https://code.claude.com/docs/en/skills#where-skills-live) |
| **Gemini CLI** | Run `gemini skills install https://github.com/mmouahidi/arabic-content-master.git`. Append `--scope workspace` for a project-specific install. Use `/skills list` to check discovery. [Gemini CLI skill setup](https://geminicli.com/docs/cli/skills/) |
| **Codex** | Place the skill folder in `~/.agents/skills/` for personal use or `.agents/skills/` in your project. Invoke it with `$arabic-content-master`. [Codex skill setup](https://developers.openai.com/codex/skills) |
| **Other chat clients** | Attach [`SKILL.md`](SKILL.md) and the relevant files from [`references/`](references/), then ask the model to apply the skill to your brief. |

For a manual install, clone the repository and copy the skill files into the client’s skill directory.

```sh
git clone https://github.com/mmouahidi/arabic-content-master.git
```

## What it covers

| Guide | Use it for |
| --- | --- |
| [UX microcopy](references/ux-microcopy.md) | Buttons, forms, payment states, errors, and notifications |
| [Arabic language](references/arabic-language.md) | Register, dialect, terminology, punctuation, and editorial style |
| [Accessibility and localization](references/accessibility-localization.md) | RTL, mixed-direction text, plurals, and accessible content |
| [Web and SEO](references/web-seo.md) | Page copy, headings, title tags, and descriptions |
| [Marketing](references/marketing.md) | Landing pages, offers, product copy, and claims tied to evidence |
| [Social and video](references/social-video.md) | Posts, scripts, on-screen text, captions, and educational content |
| [Quality and verification](references/quality-verification.md) | Source attribution, conflicting facts, and editorial QA |

[`SKILL.md`](SKILL.md) directs the agent to the relevant guides and defines seven quality checks covering facts, fidelity, language, consistency, fit, accessibility, and final review.

## Feedback

If you run into an issue, include the prompt, the client and model, the output you received, and the behavior you expected. For language feedback, include the intended audience and register.
