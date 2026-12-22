# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactGlyphs < Data.define(:font, :top_dictionary, :operators)
    # The operator of a top dictionary that says where the glyphs' charstrings
    # are.
    CHARSTRINGS = 17

    def self.of(font, operators) = new(font, font.dictionary, operators)

    def contours(glyph) = Pen.new.tap { draw(glyph, it) }.contours

    private def draw(glyph, pen) = program(shared(glyph), pen).run(charstrings[glyph])

    private def shared(glyph) = FontDictionaries.new(font, top_dictionary).private_dictionary(glyph)

    private def program(shared, pen) = OperandStack.new.then { GlyphProgram.of(subroutines(shared), it, performers(it, shared, pen)) }

    private def performers(stack, shared, pen) = operators.on(stack, shared).merge(PathOperators.new(stack, pen).by_operator)

    private def charstrings = font.index(top_dictionary.offset(CHARSTRINGS))

    private def subroutines(shared) = { local: shared.subroutines, global: font.subroutines }.transform_values { Subroutines.new(it) }
  end
  private_constant :CompactGlyphs
end
