# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LetterHeight < Data.define(:tables, :given, :letter)
    def units =
      # The OpenType specification sets a cap height or x-height that a
      # face's designer didn't to the top of the outline of H or x, and to 0
      # for a face without one, which also stands for a height not given.
      given.nonzero? || outline_top

    private def outline_top = lacks_letter? ? 0 : Outlines.of(tables)&.top(glyph) || 0

    private def lacks_letter? =
      # A letter the face lacks is mapped to the missing glyph, 0, whose
      # outline is no letter's.
      glyph.zero?

    private def glyph = glyphs.first.to_i

    private def glyphs = CharacterMap.new(tables["cmap"]).glyphs(letter)
  end
  private_constant :LetterHeight
end
