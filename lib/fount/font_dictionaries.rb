# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FontDictionaries < Data.define(:font, :top)
    # The operators of a top dictionary that say where its font dictionaries
    # are, and which of them each glyph has.
    FONTS = 0x0C24
    SELECTION = 0x0C25

    def of(glyph) = top.key?(FONTS) ? selected(glyph) : top

    private def selected(glyph) = CompactDictionary.read(fonts[selection.font(glyph)])

    private def fonts = font.index(top.offset(FONTS))

    private def selection = FontSelection.new(from(top.offset(SELECTION)))

    private def from(offset) = font.bytes.from(offset)
  end
  private_constant :FontDictionaries
end
