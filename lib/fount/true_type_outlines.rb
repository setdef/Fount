# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TrueTypeOutlines < Data.define(:tables)
    def top(glyph) = locations.range(glyph).then { |range| range.none? ? 0 : top_at(range.begin) }

    private def top_at(start) =
      # A glyph's description starts with its number of contours, and then
      # its bounds: its least x and y, and its greatest x and y.
      tables["glyf"].int16_at(start + 8)

    private def locations = (long_offsets? ? LongLocations : ShortLocations).new(tables["loca"])

    private def long_offsets? = Header.new(tables["head"]).long_offsets?
  end
  private_constant :TrueTypeOutlines
end
