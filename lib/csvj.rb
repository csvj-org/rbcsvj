# frozen_string_literal: true

require "json"

# Reader and writer for CSVJ files (https://csvj.org).
#
# The public surface is two module methods:
#
#   Csvj.parse(input)       => Csvj::Table
#   Csvj.stringify(table)   => String
#
# Strict §1 from day one: empty input, missing trailing newline, ragged
# rows, and duplicate header names are rejected. Values are restricted
# to String / Integer / Float / true / false / nil — anything else
# (arrays, objects, NaN, Infinity) is rejected on parse and on stringify.
module Csvj
  VERSION = "0.1.0"

  # A parsed CSVJ table: a header row plus zero or more data rows.
  #
  # +header+ is an Array of column names (Strings, zero or more, all
  # distinct). +rows+ is an Array of rows; each row has exactly
  # +header.length+ values (String, Integer, Float, true, false, nil).
  Table = Struct.new(:header, :rows) do
    def initialize(header = [], rows = [])
      super(header, rows)
    end
  end

  # Raised by Csvj.parse when the input is not valid CSVJ.
  class ParseError < StandardError; end

  # Raised by Csvj.stringify when the table cannot be serialized.
  class WriteError < StandardError; end

  # Parse CSVJ input (a String) into a Csvj::Table.
  #
  # Bytes are interpreted as UTF-8; raises Csvj::ParseError on any
  # input the spec says must be rejected.
  def self.parse(input)
    unless input.is_a?(String)
      raise ParseError, "input must be a String, got #{input.class}"
    end

    text = input.dup
    text.force_encoding(Encoding::UTF_8)
    unless text.valid_encoding?
      raise ParseError, "input is not valid UTF-8"
    end

    raise ParseError, "empty input" if text.empty?
    raise ParseError, "file does not end with newline" unless text.end_with?("\n")

    body = text[0...-1]
    raw_lines = body.split("\n", -1)
    lines = raw_lines.map { |line| line.end_with?("\r") ? line[0...-1] : line }

    header_values = parse_line(lines[0], "header")
    header = header_values.each_with_index.map do |v, _i|
      raise ParseError, "non-string item at csvj header" unless v.is_a?(String)

      v
    end

    seen = {}
    header.each do |name|
      raise ParseError, "duplicate header name #{name.dump}" if seen[name]

      seen[name] = true
    end

    header_len = header.length
    rows = []
    lines.drop(1).each_with_index do |line, idx0|
      idx = idx0 + 1
      row = parse_line(line, "row #{idx}")
      if row.length != header_len
        raise ParseError, "row #{idx} has #{row.length} values, header has #{header_len}"
      end

      rows << row
    end

    Table.new(header, rows)
  end

  # Serialize a Csvj::Table back to CSVJ text.
  #
  # Output is terminated by "\n". Every row must have exactly
  # +table.header.length+ values, and each value must be a String,
  # Integer, Float, true, false, or nil. Non-finite Floats (NaN /
  # ±Infinity) are rejected. Raises Csvj::WriteError on any other input.
  def self.stringify(table)
    raise WriteError, "argument must be a Csvj::Table" unless table.is_a?(Table)

    header = table.header
    raise WriteError, "header must be an Array" unless header.is_a?(Array)

    header.each_with_index do |v, i|
      raise WriteError, "header item #{i} is not a String" unless v.is_a?(String)
    end

    seen = {}
    header.each do |name|
      raise WriteError, "duplicate header name #{name.dump}" if seen[name]

      seen[name] = true
    end

    header_len = header.length
    out = [serialize_row(header)]

    table.rows.each_with_index do |row, i|
      raise WriteError, "row #{i} is not an Array" unless row.is_a?(Array)
      if row.length != header_len
        raise WriteError, "row #{i} has #{row.length} values, expected #{header_len}"
      end

      out << serialize_row(row)
    end

    out.join("\n") + "\n"
  end

  def self.parse_line(body, label)
    decoded =
      begin
        JSON.parse("[#{body}]")
      rescue JSON::ParserError => e
        raise ParseError, "#{label} parse error: #{e.message}"
      end

    raise ParseError, "#{label} parse error: not a JSON array" unless decoded.is_a?(Array)

    decoded.each_with_index do |v, i|
      case v
      when String, Integer, Float, true, false, nil
        next
      else
        raise ParseError, "#{label} parse error at item #{i}: #{v.class}"
      end
    end

    decoded
  end
  private_class_method :parse_line

  def self.serialize_row(row)
    row.each_with_index do |v, i|
      case v
      when String, Integer, true, false, nil
        next
      when Float
        if v.nan? || v.infinite?
          raise WriteError, "item #{i} is not CSVJ type-safe: non-finite number"
        end
      else
        raise WriteError, "item #{i} is not CSVJ type-safe: #{v.class}"
      end
    end

    json_text = JSON.generate(row, allow_nan: false)
    json_text[1...-1]
  end
  private_class_method :serialize_row
end
