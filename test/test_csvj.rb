# frozen_string_literal: true

# Unit tests for Csvj.parse and Csvj.stringify.
#
# Ported from csvj-org/pycsvj's test_csvj.py (itself ported from
# phpcsvj's CsvjTest.php) so the four scalar-only reference
# implementations agree on the same behavioral surface.

require "minitest/autorun"
require "csvj"

class TestCsvj < Minitest::Test
  # --- parse -----------------------------------------------------------

  def test_parse_simple_strings
    table = Csvj.parse(%Q("Header1", "Header2", "Header3"\n"Row1", "Row2", "Row3"\n))
    assert_equal ["Header1", "Header2", "Header3"], table.header
    assert_equal [["Row1", "Row2", "Row3"]], table.rows
  end

  def test_parse_mixed_types
    table = Csvj.parse(%Q("h1", "h2", "h3"\n42, 3.14, false\nnull, true, "trailing"\n))
    assert_equal ["h1", "h2", "h3"], table.header
    assert_equal [
      [42, 3.14, false],
      [nil, true, "trailing"],
    ], table.rows
  end

  def test_parse_crlf_line_endings
    table = Csvj.parse(%Q("h1","h2","h3"\r\n1,2,3\r\n))
    assert_equal ["h1", "h2", "h3"], table.header
    assert_equal [[1, 2, 3]], table.rows
  end

  def test_parse_utf8_values
    table = Csvj.parse(%Q("h1", "h2", "h3"\n"héllo", "日本語", "🚀"\n))
    assert_equal [["héllo", "日本語", "🚀"]], table.rows
  end

  def test_parse_json_escapes
    table = Csvj.parse(
      %Q("h1", "h2", "h3", "h4"\n) +
      %Q("line1\\nline2", "tab\\there", "quote\\"end", "backslash\\\\"\n)
    )
    assert_equal [["line1\nline2", "tab\there", 'quote"end', "backslash\\"]], table.rows
  end

  def test_parse_unicode_escape_surrogate_pair
    table = Csvj.parse(%Q("h1", "h2"\n"\\u00e9", "\\uD83D\\uDE00"\n))
    assert_equal [["é", "😀"]], table.rows
  end

  def test_parse_number_forms
    table = Csvj.parse(%Q("a", "b", "c", "d", "e"\n-1, 0, 1.5, 1e10, -2.5e-3\n))
    row = table.rows[0]
    assert_equal(-1, row[0]); assert_kind_of Integer, row[0]
    assert_equal 0, row[1];   assert_kind_of Integer, row[1]
    assert_equal 1.5, row[2]; assert_kind_of Float, row[2]
    assert_equal 1e10, row[3]
    assert_in_delta(-2.5e-3, row[4], 1e-12)
  end

  def test_parse_booleans_and_null
    table = Csvj.parse(%Q("h1", "h2", "h3", "h4"\ntrue, false, null, "string"\n))
    assert_equal [[true, false, nil, "string"]], table.rows
  end

  def test_parse_multiple_rows
    table = Csvj.parse(%Q("h1", "h2"\n1, 2\n3, 4\n5, 6\n))
    assert_equal [[1, 2], [3, 4], [5, 6]], table.rows
  end

  def test_parse_long_value
    long = "a" * 4096
    table = Csvj.parse(%Q("h1"\n"#{long}"\n))
    assert_equal long, table.rows[0][0]
  end

  def test_parse_trailing_null_and_empty_string
    table = Csvj.parse(%Q("a", "b", "c"\n"x", "y", null\n"p", "q", ""\n))
    assert_equal [["x", "y", nil], ["p", "q", ""]], table.rows
  end

  def test_parse_empty_header_line
    table = Csvj.parse("\n")
    assert_equal [], table.header
    assert_equal [], table.rows
  end

  def test_parse_empty_header_line_crlf
    table = Csvj.parse("\r\n")
    assert_equal [], table.header
    assert_equal [], table.rows
  end

  def test_parse_rejects_non_string_input
    assert_raises(Csvj::ParseError) { Csvj.parse(123) }
  end

  def test_parse_rejects_invalid_utf8_bytes
    assert_raises(Csvj::ParseError) { Csvj.parse("\xff\xfe\n".dup.force_encoding(Encoding::BINARY)) }
  end

  def test_reject_empty_file
    assert_raises(Csvj::ParseError) { Csvj.parse("") }
  end

  def test_reject_missing_trailing_newline
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("h1", "h2")) }
  end

  def test_reject_missing_trailing_newline_after_data_row
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("h1"\n42)) }
  end

  def test_reject_ragged_short_row
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n"x", "y"\n)) }
  end

  def test_reject_ragged_long_row
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b"\n"x", "y", "z"\n)) }
  end

  def test_reject_empty_line_in_middle
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("h1", "h2"\n\nnull, true\n)) }
  end

  def test_reject_duplicate_header_names
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "a"\n)) }
  end

  def test_reject_duplicate_empty_headers
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("", ""\n)) }
  end

  def test_reject_non_string_header
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", 42, "b"\n)) }
  end

  def test_reject_array_value
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n1, [], 3\n)) }
  end

  def test_reject_object_value
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n1, {}, 3\n)) }
  end

  def test_reject_bare_token
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n1, $, 3\n)) }
  end

  def test_reject_leading_zeros
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a"\n0123\n)) }
  end

  def test_reject_nan
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, NaN, false\n)) }
  end

  def test_reject_infinity
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, Infinity, false\n)) }
  end

  def test_reject_negative_infinity
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, -Infinity, false\n)) }
  end

  def test_reject_uppercase_true
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, True, false\n)) }
  end

  def test_reject_uppercase_null
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, Null, false\n)) }
  end

  def test_reject_single_quoted_string
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, 'hi', false\n)) }
  end

  def test_reject_bare_dot_number
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, .5, false\n)) }
  end

  def test_reject_trailing_dot_number
    assert_raises(Csvj::ParseError) { Csvj.parse(%Q("a", "b", "c"\n42, 1., false\n)) }
  end

  def test_reject_unescaped_control_char
    assert_raises(Csvj::ParseError) { Csvj.parse("\"a\", \"b\", \"c\"\n42, \"hello\x01world\", false\n") }
  end

  # --- stringify -------------------------------------------------------

  def test_stringify_simple
    out = Csvj.stringify(Csvj::Table.new(["h1", "h2"], [[1, 2], [3, 4]]))
    assert_equal %Q("h1","h2"\n1,2\n3,4\n), out
  end

  def test_stringify_mixed_types
    out = Csvj.stringify(Csvj::Table.new(
      ["a", "b", "c", "d"],
      [["x", 1, true, nil], ["y", 2.5, false, ""]],
    ))
    assert_equal %Q("a","b","c","d"\n"x",1,true,null\n"y",2.5,false,""\n), out
  end

  def test_stringify_empty_header_line
    assert_equal "\n", Csvj.stringify(Csvj::Table.new)
  end

  def test_stringify_escapes_special_chars
    out = Csvj.stringify(Csvj::Table.new(["h1"], [["line\nbreak"], ['quote"end']]))
    assert_equal %Q("h1"\n"line\\nbreak"\n"quote\\"end"\n), out
  end

  def test_stringify_preserves_utf8
    out = Csvj.stringify(Csvj::Table.new(["h1"], [["日本語"]]))
    assert_equal %Q("h1"\n"日本語"\n), out
  end

  def test_stringify_rejects_duplicate_header
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a", "a"])) }
  end

  def test_stringify_rejects_non_string_header
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a", 42])) }
  end

  def test_stringify_rejects_row_length_mismatch
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a", "b"], [[1]])) }
  end

  def test_stringify_rejects_nan
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a"], [[Float::NAN]])) }
  end

  def test_stringify_rejects_infinity
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a"], [[Float::INFINITY]])) }
  end

  def test_stringify_rejects_object_value
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a"], [[{ "k" => 1 }]])) }
  end

  def test_stringify_rejects_array_value
    assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new(["a"], [[[1, 2]]])) }
  end

  def test_stringify_rejects_non_table
    assert_raises(Csvj::WriteError) { Csvj.stringify({ header: [], rows: [] }) }
  end

  def test_round_trip
    table = Csvj::Table.new(
      ["name", "age", "active"],
      [
        ["alice", 30, true],
        ["bob", 25, false],
        ["carol", nil, true],
      ],
    )
    out = Csvj.stringify(table)
    parsed = Csvj.parse(out)
    assert_equal table, parsed
  end
end
