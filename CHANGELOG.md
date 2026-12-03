# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
