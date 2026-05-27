# rbcsvj

[![CI](https://github.com/csvj-org/rbcsvj/actions/workflows/ci.yml/badge.svg)](https://github.com/csvj-org/rbcsvj/actions/workflows/ci.yml)

Ruby reader and writer for [CSVJ](https://csvj.org) files. Ruby 3.2+.

## Overview

CSVJ is a tabular data format where each value is a JSON literal. The
spec is at <https://csvj.org>; the Go reference implementation lives at
[csvj-org/gocsvj](https://github.com/csvj-org/gocsvj), the JavaScript
reference at [csvj-org/jscsvj](https://github.com/csvj-org/jscsvj), the
PHP reference at [csvj-org/phpcsvj](https://github.com/csvj-org/phpcsvj),
the Rust reference at [csvj-org/rscsvj](https://github.com/csvj-org/rscsvj),
the Python reference at [csvj-org/pycsvj](https://github.com/csvj-org/pycsvj),
and the language-agnostic conformance suite at
[csvj-org/conformance](https://github.com/csvj-org/conformance).

The reader will enforce every §1 rule (empty input rejected; trailing
newline required; ragged rows rejected; duplicate header names
rejected; only `String | Integer | Float | true | false | nil`
permitted at value position; JSON lexical rules per RFC 8259) and pass
all 25 vectors of `csvj-org/conformance@master`.

## Parse

```ruby
require "csvj"

table = Csvj.parse(%Q("name","age"\n"alice",30\n"bob",null\n))
# table.header == ["name", "age"]
# table.rows == [
#   ["alice", 30],
#   ["bob", nil],
# ]
```

The returned `Csvj::Table` has a `header` field (`Array<String>`, zero
or more column names) and a `rows` field (`Array<Array<Value>>`) where
every row has exactly `table.header.length` values. Each value is
`String`, `Integer`, `Float`, `true`, `false`, or `nil`.

Parsing rejects every input the spec says must be rejected — see the
[conformance suite](https://github.com/csvj-org/conformance) for the
full list. Invalid input raises `Csvj::ParseError`.

## Serialize

```ruby
require "csvj"

text = Csvj.stringify(Csvj::Table.new(
  ["name", "age"],
  [
    ["alice", 30],
    ["bob", nil],
  ],
))
# text == %Q("name","age"\n"alice",30\n"bob",null\n)
```

The output is always spec-compliant CSVJ: terminated by `\n`, every row
has exactly `table.header.length` values, and every value is encoded as
a JSON literal.

## Status

`Csvj.parse` and `Csvj.stringify` are implemented to strict §1: empty
input, missing trailing newline, ragged rows, and duplicate header
names are rejected; values are restricted to `String`, `Integer`,
`Float`, `true`, `false`, or `nil`; `Float::NAN` and `Float::INFINITY`
are rejected on both read and write. The public surface is
`Csvj::Table`, `Csvj::ParseError`, `Csvj::WriteError`, `Csvj.parse`,
`Csvj.stringify`. All 25 vectors of
[csvj-org/conformance@master](https://github.com/csvj-org/conformance)
pass locally; CI wires the same suite in via a `conformance` job.

## Install

```sh
gem install rbcsvj
```

(Not yet published to RubyGems — see
[PLAN.md §6d](https://github.com/csvj-org/website) for the publication
checklist. The gem name is `rbcsvj`; the require path is `csvj` —
mirrors pycsvj's distribution-vs-import split and phpcsvj's package-vs-
namespace split.)

## License

MIT — see [LICENSE](LICENSE).
