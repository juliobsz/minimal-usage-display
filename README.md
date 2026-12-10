<div align="center">

# Minimal Usage Display

**Your providers' usage limits at a glance, in T3 Code's sidebar.**

<p>
  <a href="https://github.com/pingdotgg/t3code"><img src="https://img.shields.io/badge/for-T3_Code_desktop-1b1b19?style=flat-square" alt="For the T3 Code desktop app"></a>
  <a href="#install"><img src="https://img.shields.io/badge/platforms-Windows_%7C_macOS_%7C_Linux-1b1b19?style=flat-square" alt="Windows, macOS and Linux"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-1b1b19?style=flat-square" alt="MIT license"></a>
</p>

<p>
  <a href="#install"><img src="https://img.shields.io/badge/Install-one_command-d7d7d0?style=for-the-badge&labelColor=1b1b19" alt="Install with one command"></a>
</p>

[Install](#install) · [Reading a ring](#reading-a-ring) · [Updating](#after-t3-code-updates) · [Uninstall](#uninstall) · [How it works](#how-it-works) · [FAQ](#faq)

</div>

<p align="center">
  <img src="assets/demo.gif" alt="Hovering three rings in T3 Code's sidebar footer, each showing its session and weekly limits" width="720">
</p>

One ring per provider, next to Settings in the sidebar footer. The top half is your 5-hour
session, the bottom half your week. Hover for the numbers, click for the Usage page.

## Install

You need the [T3 Code desktop app](https://t3.codes) and [Git](https://git-scm.com/downloads).

### Ask your agent

Paste this into a T3 Code thread:

```text
Install Minimal Usage Display for my T3 Code desktop app by following
https://github.com/juliobsz/minimal-usage-display#install. Run the installer
for my OS, then tell me the folder to paste into View → Use Custom Frontend….
```

### Or run it yourself

**Windows** (PowerShell):

```powershell
irm https://raw.githubusercontent.com/juliobsz/minimal-usage-display/main/install.ps1 | iex
```

**macOS and Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/juliobsz/minimal-usage-display/main/install.sh | bash
```

The first run takes a few minutes and ends by copying a folder path to your clipboard. Then,
once:

1. In T3 Code open **View → Use Custom Frontend…** (on Windows and Linux, press <kbd>Alt</kbd> to show the menu).
2. Paste the folder, `~/.minimal-usage-display/frontend`.
3. Choose **Trust and Use**.

Providers without reported limits don't get a ring. If none of yours report any, the usual
**Usage** button stays.

## Reading a ring

| | |
|---|---|
| **Top half** | 5-hour session window. Full means untouched |
| **Bottom half** | Weekly window |
| **Hover** | `Session · 45% left · in 22m` and `Weekly · 72% left · in 2d 23h` |
| **Click** | Opens the Usage page |

Accounts on the same provider share a ring, combined the way T3 Code's Limits page does.

## After T3 Code updates

Run the install command again. It rebuilds for the new version into the same folder and T3
Code reloads by itself.

Until you do, T3 Code keeps the old build, which may not match the new app. **View → Restore
Bundled Frontend** always takes you back to the stock UI.

<details>
<summary>Options</summary>

| Variable | Default | |
|---|---|---|
| `T3_VERSION` | the version T3 Code last started | Build for a specific version |
| `MINIMAL_USAGE_DISPLAY_HOME` | `~/.minimal-usage-display` | Where the source and build live |
| `T3CODE_HOME` | `~/.t3` | T3 Code's data folder |

</details>

## Uninstall

1. In T3 Code choose **View → Restore Bundled Frontend**.
2. Delete `~/.minimal-usage-display`.

## How it works

T3 Code's desktop app can load a [custom frontend](https://t3.codes/docs/custom-frontends),
a build of its own web UI. The installer downloads the official source at the version you
have installed, applies [the patch](patches/minimal-usage-display.patch), builds it with
[Vite+](https://viteplus.dev) and copies the result to `~/.minimal-usage-display/frontend`.

No prebuilt files are published, so what runs is T3 Code's source plus a patch you can read
in a minute. [CI](https://github.com/juliobsz/minimal-usage-display/actions/workflows/compat.yml)
builds it against the newest stable and nightly T3 Code every 6 hours.

## FAQ

<details>
<summary><b>"The patch doesn't fit T3 Code …"</b></summary>

That release changed the sidebar. Check the
[issues](https://github.com/juliobsz/minimal-usage-display/issues) or open one with your
version. Meanwhile, **View → Restore Bundled Frontend** puts you back on the stock UI.
</details>

<details>
<summary><b>"No release tag … upstream"</b></summary>

Your T3 Code is a local or preview build with no public source to patch. Builds from
[t3.codes](https://t3.codes) always have one.
</details>

<details>
<summary><b>Is this safe?</b></summary>

A custom frontend runs with your desktop permissions, like T3 Code's own UI. Read
[the patch](patches/minimal-usage-display.patch) and the installer
([PowerShell](install.ps1), [bash](install.sh)) first; both are short. Nothing leaves your
machine: the rings read the same data as T3 Code's Usage page.
</details>

---

Unofficial. Not affiliated with or endorsed by T3 Tools, Inc. "T3 Code" is their trademark.
[MIT](LICENSE).
