# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FontDictionaries < Data.define(:font, :top)
    # The operators of a top dictionary that say where its font dictionaries
    # are, and which of them each glyph has.
    FONTS = 0x0C24
    SELECTION = 0x0C25

    def private_dictionary(glyph) = PrivateDictionary.new(font, top.key?(FONTS) ? selected(glyph) : top)

    private def selected(glyph) = CompactDictionary.read(fonts[number(glyph)])

    private def number(glyph) =
      # A font with one font dictionary may leave the selection out.
      top.key?(SELECTION) ? selection.font(glyph) : 0

    private def fonts = font.index(top.offset(FONTS))

    private def selection = FontSelection.new(from(top.offset(SELECTION)))

    private def from(offset) = font.bytes.from(offset)
  end
  private_constant :FontDictionaries
end
