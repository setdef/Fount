# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactGlyphs < Data.define(:font, :top_dictionary)
    # The operator of a top dictionary that says where the glyphs' charstrings
    # are.
    CHARSTRINGS = 17

    def self.of(font) = new(font, font.dictionary)

    def fill_rule = font.fill_rule

    def contours(glyph) = GlyphProgram.of(subroutines(glyph), limit).contours(charstrings[glyph])

    private def charstrings = font.index(top_dictionary.offset(CHARSTRINGS))

    private def limit = RunLimit.new(font.bytes.size)

    private def subroutines(glyph) = { local: private_dictionary(glyph).subroutines, global: font.subroutines }.transform_values { Subroutines.new(it) }

    private def private_dictionary(glyph) = PrivateDictionary.new(font, font_dictionary(glyph))

    private def font_dictionary(glyph) = FontDictionaries.new(font, top_dictionary).of(glyph)
  end
  private_constant :CompactGlyphs
end
