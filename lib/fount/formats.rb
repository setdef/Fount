# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Formats < Data.define(:table, :classes)
    def of(bytes) = classes.fetch(bytes.uint16_at(0)) { |format| raise Malformed, "a #{table} table has no format #{format}" }.new(bytes)
  end

  # A coverage table in format 1 lists its glyphs, and one in format 2
  # lists ranges of them.
  COVERAGE = Formats.new("coverage", { 1 => GlyphList, 2 => CoveredRanges }.freeze)

  # A class definition table in format 1 gives a class to each of a range
  # of glyphs, and one in format 2 to each range of glyphs it lists. A
  # glyph it doesn't give a class is in class 0.
  CLASS_DEFINITION = Formats.new("class definition", { 1 => ClassArray, 2 => ClassRanges }.freeze)

  private_constant :Formats, :COVERAGE, :CLASS_DEFINITION
end
