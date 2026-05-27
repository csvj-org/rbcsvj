# Changelog

All notable changes to this project will be documented in this file. The
format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This project does not follow Semantic Versioning until 1.0.0; before
then breaking changes may occur in any release.

## [Unreleased]

### Added

- Initial repository scaffolding: gemspec-built gem `rbcsvj` (require
  path `csvj`, top-level module `Csvj` — mirrors pycsvj's distribution-
  vs-import split and phpcsvj's package-vs-namespace split), Minitest,
  Bundler, GHA CI matrix over Ruby 3.2 / 3.3 / 3.4 with SHA-pinned
  third-party actions, Dependabot config for bundler and github-actions,
  MIT license, three-section README.
- `Csvj.parse` and `Csvj.stringify` are placeholders raising
  `Csvj::ParseError` / `Csvj::WriteError` with "not yet implemented"
  messages so consumers can pin against the public surface
  (`Csvj::Table`, `Csvj::ParseError`, `Csvj::WriteError`, `Csvj.parse`,
  `Csvj.stringify`) before the reader/writer lands (PLAN §7d.2).
