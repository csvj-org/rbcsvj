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
- `Csvj.parse` reader and `Csvj.stringify` writer with strict §1
  enforcement: empty input rejected, trailing newline required, ragged
  rows rejected, duplicate header names rejected, values restricted to
  `String | Integer | Float | true | false | nil` (with non-finite
  Floats rejected on both parse and stringify; Ruby's stdlib JSON
  rejects `NaN` / `Infinity` parse tokens by default). 51-case
  Minitest suite ported from pycsvj plus local verification against
  all 25 vectors of
  [csvj-org/conformance@master](https://github.com/csvj-org/conformance).
