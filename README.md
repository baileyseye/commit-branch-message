# Branch Commit Message

**[English](README.md)** · [Русский](README.ru.md)

<p align="left">
  <a href="https://github.com/baileyseye/commit-branch-message/actions/workflows/build.yml"><img src="https://github.com/baileyseye/commit-branch-message/actions/workflows/build.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT">
  <img src="https://img.shields.io/badge/Java-21%2B-orange?logo=openjdk&logoColor=white" alt="Java 21+">
</p>

<p align="center">
  <img src="docs/marketplace/logo-512.png" width="128" height="128" alt="Branch Commit Message logo">
</p>

Branch Commit Message fills the commit message with the name of the current Git
branch when the Commit window opens. The subject is ready before you start typing,
the blank line Git expects is already there, and the caret is on the body line.

## How it works

<p align="center">
  <img src="docs/marketplace/before-after.gif" width="100%" alt="Before: an empty commit message. After opening Commit: the current branch is the subject, a blank line follows, and the caret is on the body line.">
</p>

The subject is the current branch, the blank line required by Git is already
there, and the caret waits on the body line. If you do not add a body, Git
receives only the branch name as the subject; the platform trims the trailing
blank line.

The plugin offers the branch name only once, when you first open Commit on a
branch. After that the message belongs to you: what you type — or the fact that
you cleared it — is remembered per branch and restored when you switch back.

## Features

- Works in the new Commit tool window and in the classic commit dialog.
- Inserts the branch name and the caret only once, when a branch is first visited.
- Remembers what you typed per branch and restores it when you switch back.
- Remembers an intentionally emptied message and never fills the branch name back in.
- Does nothing in detached HEAD state.
- Handles projects with multiple Git repositories.
- No background services, no network access, no telemetry.

## Compatibility

IntelliJ IDEA **2026.2 (build 262)** and newer.

## Installation

### From JetBrains Marketplace

1. Open **Settings → Plugins → Marketplace**.
2. Search for **Branch Commit Message**.
3. Click **Install** and restart the IDE if asked.

### From a ZIP file

1. Download the plugin ZIP.
2. Open **Settings → Plugins**.
3. Click the gear icon → **Install Plugin from Disk...**
4. Select the ZIP and restart the IDE.

## Usage

1. Open a Git repository and check out a branch, for example
   `feature/JIRA-123-login`.
2. Change a file and open the Commit tool window (`Alt+0`).
3. The message already contains the branch name, a blank line, and the caret on
   the third line.
4. Type the commit body if needed and commit.

## License

MIT. See [LICENSE](LICENSE).

## Links

- Source code: <https://github.com/baileyseye/commit-branch-message>
- Issues: <https://github.com/baileyseye/commit-branch-message/issues>
