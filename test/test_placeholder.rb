# frozen_string_literal: true

# Smoke tests for the placeholder public surface.
#
# These exist so CI exercises something on day one. They will be
# replaced by the real reader/writer tests in PLAN §7d.2.

require "minitest/autorun"
require "csvj"

class TestPlaceholder < Minitest::Test
  def test_parse_is_placeholder
    err = assert_raises(Csvj::ParseError) { Csvj.parse("\n") }
    assert_match(/not yet implemented/, err.message)
  end

  def test_stringify_is_placeholder
    err = assert_raises(Csvj::WriteError) { Csvj.stringify(Csvj::Table.new) }
    assert_match(/not yet implemented/, err.message)
  end

  def test_table_default_is_empty
    table = Csvj::Table.new
    assert_equal [], table.header
    assert_equal [], table.rows
  end

  def test_parse_error_is_standard_error
    assert_operator Csvj::ParseError, :<, StandardError
  end

  def test_write_error_is_standard_error
    assert_operator Csvj::WriteError, :<, StandardError
  end
end
