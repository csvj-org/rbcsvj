# frozen_string_literal: true

# Reader and writer for CSVJ files (https://csvj.org).
#
# The public surface is two module methods:
#
#   Csvj.parse(input)       => Csvj::Table
#   Csvj.stringify(table)   => String
#
# Both are placeholders until the reader/writer implementation lands
# (PLAN §7d.2).
module Csvj
  VERSION = "0.1.0"

  # A CSVJ value: String, Integer, Float, true, false, or nil.
  # CSVJ inherits JSON's value model restricted to scalars (no nested
  # arrays or objects).

  # A parsed CSVJ table: a header row plus zero or more data rows.
  #
  # +header+ is an Array of column names (strings, zero or more, all
  # distinct). +rows+ is an Array of rows; each row has exactly
  # +header.length+ value entries (String, Integer, Float, true, false,
  # or nil).
  Table = Struct.new(:header, :rows) do
    def initialize(header = [], rows = [])
      super(header, rows)
    end
  end

  # Raised by Csvj.parse when the input is not valid CSVJ.
  class ParseError < StandardError; end

  # Raised by Csvj.stringify when the table cannot be serialized.
  class WriteError < StandardError; end

  # Parse CSVJ input into a Csvj::Table.
  #
  # Not yet implemented — raises Csvj::ParseError with a
  # "not yet implemented" message. The signature is stable.
  def self.parse(_input)
    raise ParseError, "Csvj.parse is not yet implemented"
  end

  # Serialize a Csvj::Table back to CSVJ text.
  #
  # Not yet implemented — raises Csvj::WriteError with a
  # "not yet implemented" message. The signature is stable.
  def self.stringify(_table)
    raise WriteError, "Csvj.stringify is not yet implemented"
  end
end
