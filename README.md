<div align="center">

# Minimal Usage Display

**Your Claude, Codex and Gemini limits at a glance, right in T3 Code's sidebar.**

<p>
  <a href="https://github.com/pingdotgg/t3code"><img src="https://img.shields.io/badge/for-T3_Code_desktop-1b1b19?style=flat-square" alt="For the T3 Code desktop app"></a>
  <a href="#install"><img src="https://img.shields.io/badge/platforms-Windows_%7C_macOS_%7C_Linux-1b1b19?style=flat-square" alt="Windows, macOS and Linux"></a>
  <a href="https://github.com/juliobsz/minimal-usage-display/actions/workflows/compat.yml"><img src="https://img.shields.io/github/actions/workflow/status/juliobsz/minimal-usage-display/compat.yml?style=flat-square&label=latest%20T3%20Code&color=1b1b19" alt="Builds against the latest T3 Code"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-1b1b19?style=flat-square" alt="MIT license"></a>
  <a href="#unofficial"><img src="https://img.shields.io/badge/unofficial-not_affiliated_with_T3_Tools-1b1b19?style=flat-square" alt="Unofficial"></a>
</p>

<p>
  <a href="#install"><img src="https://img.shields.io/badge/Install-one_command-d7d7d0?style=for-the-badge&labelColor=1b1b19" alt="Install with one command"></a>
</p>

[Demo](#demo) · [Install](#install) · [Reading a ring](#reading-a-ring) · [Updating](#after-t3-code-updates) · [Uninstall](#uninstall) · [How it works](#how-it-works) · [FAQ](#faq)

</div>

<p align="center">
  <img src="assets/demo.gif" alt="Hovering three rings in T3 Code's sidebar footer. Each shows a tooltip: Antigravity, Session 96% left, Weekly 17% left; Claude, Session 45% left, Weekly 72% left; Codex, Session 52% left, Weekly 68% left" width="720">
</p>

One small ring per provider sits next to Settings in the sidebar footer, like the usage
indicator on chatgpt.com. The top half shows your 5-hour session, the bottom half your week.
Hover for exact numbers and reset times, click for the full Usage page.

## Demo

The GIF above is the real thing, recorded in T3 Code. There's also an
[MP4 version](assets/demo.mp4).

## Install

You need the [T3 Code desktop app](https://t3.codes) and [Git](https://git-scm.com/downloads).
The installer sets up everything else.

**Windows** (PowerShell):

```powershell
irm https://raw.githubusercontent.com/juliobsz/minimal-usage-display/main/install.ps1 | iex
```

**macOS and Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/juliobsz/minimal-usage-display/main/install.sh | bash
```

The first run takes a few minutes. When it's done it prints a folder path and copies it to
your clipboard. Then, once:

1. In T3 Code open **View → Use Custom Frontend…** (on Windows and Linux, press <kbd>Alt</kbd> to show the menu).
2. Paste the folder, `~/.minimal-usage-display/frontend`.
3. Choose **Trust and Use**.

The window reloads with the rings. Your threads, agents and settings stay as they are.

> [!NOTE]
> Rings appear for providers that report subscription limits: Claude, Codex, Antigravity and
> anything you've connected through a usage hub. If none of yours do, the usual **Usage**
> button stays in their place.

## Reading a ring

<table>
<tr><td><b>Top half</b></td><td>The 5-hour session window. Full means untouched.</td></tr>
<tr><td><b>Bottom half</b></td><td>The weekly window.</td></tr>
<tr><td><b>Logo</b></td><td>Claude, OpenAI for Codex, and Gemini's spark for Antigravity, which shows its Gemini limits.</td></tr>
<tr><td><b>Hover</b></td><td><code>Session · 45% left · in 22m</code> and <code>Weekly · 72% left · in 2d 23h</code></td></tr>
<tr><td><b>Click</b></td><td>Opens T3 Code's Usage page.</td></tr>
</table>

Several accounts on one provider share a ring, combined the same way T3 Code's own Limits
page combines them. The numbers update live as T3 Code reads your limits.

## After T3 Code updates

Run the same install command again. It builds for your new version into the same folder,
and T3 Code reloads by itself; there's nothing to re-select.

A custom frontend has to match the app it runs in, so after an update T3 Code keeps showing
the old build until you do. If something looks off, **View → Restore Bundled Frontend** always
gets you back to the stock UI.

<details>
<summary>Options</summary>

| Variable | Default | What it does |
|---|---|---|
| `T3_VERSION` | the version T3 Code last started | Build for a specific version, e.g. `0.1.16-nightly.20261210.6017` |
| `MINIMAL_USAGE_DISPLAY_HOME` | `~/.minimal-usage-display` | Where the source and built frontend live |
| `T3CODE_HOME` | `~/.t3` | T3 Code's data folder, if you moved it |

```bash
T3_VERSION=0.1.15 bash install.sh
```

</details>

## Uninstall

1. In T3 Code choose **View → Restore Bundled Frontend**.
2. Delete `~/.minimal-usage-display`.

Vite+ stays installed; remove it with `vp implode` if you don't use it.

## How it works

T3 Code's desktop app can load a [custom frontend](https://t3.codes/docs/custom-frontends):
your own build of its web UI, served by the app you already have. This repo is a small patch
to that UI, not a copy of it. The installer:

1. Reads the version T3 Code last started (`~/.t3/userdata/desktop-last-started-version`).
2. Downloads the official source at exactly that release from
   [pingdotgg/t3code](https://github.com/pingdotgg/t3code), with a shallow clone.
3. Applies [`patches/minimal-usage-display.patch`](patches/minimal-usage-display.patch).
4. Builds the web app with [Vite+](https://viteplus.dev), the toolchain T3 Code uses,
   installing it first if needed.
5. Copies the build to `~/.minimal-usage-display/frontend`, which T3 Code watches.

The patch touches three files in `apps/web/src/components/sidebar/`:

| File | Change |
|---|---|
| `SidebarUsageRings.tsx` | New. The rings and tooltips, reading the same limit data as the Usage page |
| `SidebarChrome.tsx` | Places the rings in the footer, and shows the Usage button only when there are no rings |
| `DesktopUpdateStatusIcon.tsx` | Footer icons drawn at 18px, so every icon in the row is the same size |

No prebuilt files are published: you build from T3 Code's own source on your machine, so
what runs is always upstream code plus a patch you can read in a minute.
[CI](https://github.com/juliobsz/minimal-usage-display/actions/workflows/compat.yml) runs the installer
against the newest stable and nightly T3 Code every 6 hours, so a break shows up here
before it reaches you.

## FAQ

<details>
<summary><b>"The patch doesn't fit T3 Code …"</b></summary>

T3 Code changed the sidebar in that release. Check the
[issues](https://github.com/juliobsz/minimal-usage-display/issues) or open one with your version; until
it's fixed, **View → Restore Bundled Frontend** puts you back on the stock UI.
</details>

<details>
<summary><b>"No release tag … upstream"</b></summary>

Your T3 Code is a local or preview build with no matching public release, so there's no
source to patch. Builds installed from [t3.codes](https://t3.codes) always have one.
</details>

<details>
<summary><b>Is this safe?</b></summary>

A custom frontend runs with your desktop permissions, the same as T3 Code's own UI. Read
[the patch](patches/minimal-usage-display.patch) and the installer
([PowerShell](install.ps1), [bash](install.sh)) before running them; both are short. The
installer only writes to `~/.minimal-usage-display` (plus Vite+'s own folder if it installs it), and
the only things it downloads are T3 Code's source, its dependencies, Vite+ and the patch.
</details>

<details>
<summary><b>Does it work with the T3 Code web app or mobile?</b></summary>

No, custom frontends are a desktop feature. It works in the desktop app on Windows, macOS
and Linux.
</details>

<details>
<summary><b>Where do the numbers come from?</b></summary>

From T3 Code itself: the same live limit readings its Usage page shows, including accounts
from usage hubs. Nothing is fetched separately, and nothing leaves your machine.
</details>

## Unofficial

Minimal Usage Display is an independent project. It is not affiliated with, endorsed by, or maintained
by T3 Tools, Inc. "T3 Code" is a trademark of T3 Tools, Inc. and is used here only to say what
this patch works with. The patch modifies
[T3 Code's MIT-licensed source](https://github.com/pingdotgg/t3code); this repo is MIT too
([LICENSE](LICENSE)).
