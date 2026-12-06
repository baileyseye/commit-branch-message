# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.1] - 2026-12-06

### Fixed

- Clearing the commit message is now respected: the plugin no longer inserts the
  branch name again when the message becomes empty.
- The branch name and the caret are inserted only once, when a branch is visited
  for the first time. After that the branch keeps the user's text or the empty
  state.

## [1.1.0] - 2026-12-06

### Added

- Remembers the commit message per Git branch and restores it when you return
  to that branch.

### Changed

- The message is filled only when it is empty: on a branch without a saved
  message, when the commit window opens without text, and after a commit clears
  the message. A message you typed is never replaced.
- Switching to another branch now shows that branch's saved message, or the
  branch name and caret when it has no saved message yet.

## [1.0.0] - 2026-12-03

### Added

- Prefills the commit message with the current Git branch name.
- Adds the mandatory blank line between the subject and the commit body.
- Places the caret on the body line, ready for typing.
- Refreshes the subject when the current branch changes, unless the user has
  already started editing the message.
- Supports the new Commit tool window and the classic commit dialog.
- Does nothing in detached HEAD state.
- Plugin logo for light and dark IDE themes.
- Unit tests for message formatting.
- GitHub Actions build workflow.
- Marketplace signing and publishing configuration.
