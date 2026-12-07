# JetBrains Marketplace listing kit

This file contains the ready-to-paste listing data for JetBrains Marketplace.
For the publishing process itself, see [docs/PUBLISHING.md](docs/PUBLISHING.md).

## Listing summary

| Field | Value |
| --- | --- |
| Name | Branch Commit Message |
| Tagline | Prefills commit messages with the current Git branch name. |
| Category | Version Control |
| Tags | `VCS` |
| License | MIT |
| Pricing | Free |
| Compatibility | IntelliJ IDEA 2026.2 (build 262) and newer |
| Source code | https://github.com/baileyseye/commit-branch-message |
| Issue tracker | https://github.com/baileyseye/commit-branch-message/issues |

## Short description

> Prefills commit messages with the current Git branch name.

## Full description

Copy the Markdown below into the plugin description field. The same text is
already embedded in `src/main/resources/META-INF/plugin.xml` as HTML, so the
Marketplace page can also use the description from the plugin archive. If the
Marketplace editor renders HTML instead of Markdown, use the description already
packaged in the plugin and leave the field untouched.

The preview image is loaded from the `main` branch, so push
`docs/marketplace/before-after-1200x760.png` before pasting the description.

---

Prefills commit messages with the current Git branch name.

When you open the Commit tool window, the subject already contains the current
branch, the mandatory blank line is in place, and the caret is on the body line.

<img src="https://raw.githubusercontent.com/baileyseye/commit-branch-message/main/docs/marketplace/before-after-1200x760.png" width="800" alt="Before: an empty commit message. After opening Commit: the current branch is the subject, a blank line follows, and the caret is on the body line.">

The branch name is offered once per branch. After that the message belongs to
you: what you type, or the fact that you cleared it, is remembered per branch and
restored when you switch back.

### Features

- Works in the new Commit tool window and in the classic commit dialog.
- Inserts the branch name and the caret only once, when a branch is first visited.
- Remembers what you typed per branch and restores it when you switch back.
- Remembers an intentionally emptied message and never fills the branch name back in.
- Does nothing in detached HEAD state.
- Handles projects with multiple Git repositories.
- No background services, no network access, no telemetry.

### Compatibility

IntelliJ IDEA 2026.2 (build 262) and newer.

### Installation

1. Open **Settings → Plugins → Marketplace**.
2. Search for **Branch Commit Message**.
3. Click **Install** and restart the IDE if asked.

### Source code

https://github.com/baileyseye/commit-branch-message

### License

MIT.

---

## What's new (1.1.1)

- Clearing the commit message is respected: the branch name is not inserted again.
- The branch name and the caret are inserted only once, when a branch is first
  visited.
- Drafts and intentionally empty messages are kept per branch.

## What's new (1.1.0)

- Commit messages are remembered per branch and restored when you switch back.
- A message you typed is never lost.

## What's new (1.0.0)

- Initial release.
- Prefills the commit message with the current Git branch name.
- Adds the mandatory blank line and places the caret on the body line.
- Refreshes the subject when the branch changes until you start editing.
- Plugin logo for light and dark IDE themes.

## Logo and media

- Plugin logo (light theme): `src/main/resources/META-INF/pluginIcon.svg`
- Plugin logo (dark theme): `src/main/resources/META-INF/pluginIcon_dark.svg`
- Store logo: `docs/marketplace/logo-512.png`, `logo-80.png`, `logo-40.png`
- Animated demo for the Media section: `docs/marketplace/before-after.gif`
  (1200 × 760, 7.5 s, loops)
- Static version for the description: `docs/marketplace/before-after-1200x760.png`
- Regenerate logos: `.\scripts\generate-marketplace-logo.ps1`
- Regenerate the demo and the static preview:
  `.\scripts\generate-marketplace-preview.ps1`

The preview script needs Google Chrome (or Microsoft Edge), Python 3 with
Pillow, and network access on the first run: the fonts are downloaded once into
`build/marketplace-preview/fonts`.

The plugin logo is packaged automatically. It does not need a separate upload.

The preview is a designed diagram, not a raw IDE screenshot. It shows the exact
message the plugin produces: the current branch as the subject, the blank line
required by Git, and the caret on the body line. The GIF adds the one thing a
static image cannot: the empty field, the branch name being inserted, the caret
settling on line 3, and a short commit body being typed.

### Media upload

1. Open the plugin admin page → **Media** → **Add screenshot**.
2. Upload `docs/marketplace/before-after.gif` first. Keep the original 1200 × 760
   size; do not crop it.
3. Add `docs/marketplace/before-after-1200x760.png` as a static fallback.
4. Use the same PNG in the description with `width="800"` as shown above. Do not
   embed the GIF in the description: Marketplace shows a GIF in Media, while the
   description is also rendered inside the IDE, where a static image is safer.

JetBrains recommends 1200 × 760 screenshots and allows GIF for actions, so both
files use that size.

## Upload settings

| Setting | Value |
| --- | --- |
| Vendor | `baileyseye` (create the same vendor profile in Marketplace) |
| Release channel | `default` (stable) |
| Contains ads | No |
| Paid / freemium | No, select **Free** |
| Product descriptor | Do not add one; it is only for paid or freemium plugins |
| Source code URL | https://github.com/baileyseye/commit-branch-message |
| License URL | https://github.com/baileyseye/commit-branch-message/blob/main/LICENSE |

## Optional: GitHub repository description

> IntelliJ IDEA plugin that prefills the commit message with the current Git
> branch name.

Suggested GitHub topics: `intellij-plugin`, `intellij-idea`, `git`, `commit-message`,
`vcs`.
