# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactGlyphs < Data.define(:font, :top_dictionary, :operators)
    # The operator of a top dictionary that says where the glyphs' charstrings
    # are.
    CHARSTRINGS = 17

    def self.of(font, operators) = new(font, font.dictionary, operators)

    def contours(glyph) = program(shared(glyph)).contours(charstrings[glyph])

    private def shared(glyph) = FontDictionaries.new(font, top_dictionary).private_dictionary(glyph)

    private def program(shared) = GlyphDrawing.new.then { GlyphProgram.new(subroutines(shared), limit, it, performers(it, shared)) }

    private def performers(drawing, shared) = Performers.of(drawing, operators.on(drawing.stack, shared))

    private def charstrings = font.index(top_dictionary.offset(CHARSTRINGS))

    private def limit = RunLimit.new(font.bytes.size)

    private def subroutines(shared) = { local: shared.subroutines, global: font.subroutines }.transform_values { Subroutines.new(it) }
  end
  private_constant :CompactGlyphs
end
