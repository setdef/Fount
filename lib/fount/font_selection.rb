# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FontSelection < Data.define(:bytes)
    # The forms of a selection, by the number that starts it: a font
    # dictionary for each glyph, for each range of glyphs, or for each range in
    # wider numbers.
    FORMS = {
      0 => -> (bytes, glyph) { UnsignedNumbers.new(bytes, 1)[glyph] },
      3 => -> (bytes, glyph) { FontRanges.new(bytes, 2, 1).font(glyph) },
      4 => -> (bytes, glyph) { FontRanges.new(bytes, 4, 2).font(glyph) },
    }.freeze

    def font(glyph) = form.call(bytes.from(1), glyph)

    private def form = FORMS.fetch(UnsignedNumbers.new(bytes, 1)[0]) { raise Malformed, "font dictionaries are selected in an unknown form, #{it}" }
  end
  private_constant :FontSelection
end
