# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FontRanges < Data.define(:bytes, :glyph_width, :font_width)
    def font(glyph) = number(start(index(glyph)) + glyph_width, font_width)

    private def index(glyph) = (0...count).bsearch { finish(it) > glyph } || raise(Malformed, "no font dictionary is selected for glyph #{glyph}")

    private def finish(index) =
      # A range ends where the next one starts, and after the last range is the
      # glyph that would start the next.
      number(start(index + 1), glyph_width)

    private def start(index) = glyph_width + (stride * index)

    private def stride = glyph_width + font_width

    private def count = number(0, glyph_width)

    private def number(offset, width) = UnsignedNumbers.new(bytes.from(offset), width)[0]
  end
  private_constant :FontRanges
end
