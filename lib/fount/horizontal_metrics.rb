# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class HorizontalMetrics < Data.define(:bytes, :count)
    def self.of(tables) = new(tables["hmtx"], HorizontalHeader.new(tables["hhea"]).metric_count)

    def advances(glyphs) = glyphs.map { advance(it) }

    def advance(glyph) =
      # A glyph past the long metrics is as wide as the last of them.
      bytes.uint16_at(4 * [glyph, last].min)

    def bearing(glyph) =
      # A bearing follows the advance of each long metric, and the glyphs
      # past them have bearings alone.
      bytes.int16_at(2 * (glyph + advances_through(glyph)))

    private def last = count.positive? ? count - 1 : raise(Malformed, "a horizontal metrics table has no advances")

    private def advances_through(glyph) = [glyph + 1, count].min
  end
  private_constant :HorizontalMetrics
end
