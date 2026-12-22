# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphData < Data.define(:bytes, :locations)
    def self.of(tables) = new(tables["glyf"], form(tables).new(tables["loca"]))

    def self.form(tables) = Header.new(tables["head"]).long_offsets? ? LongLocations : ShortLocations

    def top(glyph) = locations.range(glyph).then { |range| range.none? ? 0 : top_at(range.begin) }

    def description(glyph) = locations.range(glyph).then { part(it.begin, it.end) }

    private def part(start, finish) = (finish < start) ? raise(Malformed, "a glyph's description ends before it starts") : Bytes.of(bytes.slice(start, finish - start))

    private def top_at(start) =
      # A glyph's description starts with its number of contours, and then
      # its bounds: its least x and y, and its greatest x and y.
      bytes.int16_at(start + 8)
  end
  private_constant :GlyphData
end
