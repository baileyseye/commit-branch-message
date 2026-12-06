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

---

Prefills commit messages with the current Git branch name.

When you open the Commit tool window, the subject already contains the current
branch, the mandatory blank line is in place, and the caret is on the body line.

```text
Before                          After opening Commit
┌──────────────────────┐        ┌──────────────────────────────┐
│ Commit Message       │        │ Commit Message               │
├──────────────────────┤        ├──────────────────────────────┤
│                      │        │ feature/JIRA-123-login       │
│                      │  ───►  │                              │
│                      │        │ ▌                            │
└──────────────────────┘        └──────────────────────────────┘
```

The generated message is:

```text
feature/JIRA-123-login   ← subject: the current branch
                         ← blank line required by Git
▌                        ← caret is here, ready for the commit body
```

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
- Feature preview for the Media section:
  `docs/marketplace/how-it-works-1200x760.png`
- Regenerate logos: `.\scripts\generate-marketplace-logo.ps1`
- Regenerate the feature preview: `.\scripts\generate-marketplace-preview.ps1`

The plugin logo is packaged automatically. It does not need a separate upload.
The feature preview is a 1200 × 760 image built from the same ASCII diagram as
the description. It is not a screenshot: it shows exactly how the commit message
is filled and stays readable at any size.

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
