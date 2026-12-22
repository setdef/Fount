# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Outlines < Data.define(:glyphs, :locations)
    def self.of(tables) = tables.found("glyf")&.then { new(it, locations(tables)) }

    def self.locations(tables) = (Header.new(tables["head"]).long_offsets? ? LongLocations : ShortLocations).new(tables["loca"])

    def top(glyph) = locations.range(glyph).then { |range| range.none? ? 0 : top_at(range.begin) }

    private def top_at(start) =
      # A glyph's description starts with its number of contours, and then
      # its bounds: its least x and y, and its greatest x and y.
      glyphs.int16_at(start + 8)
  end
  private_constant :Outlines
end
