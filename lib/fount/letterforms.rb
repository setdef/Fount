# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Letterforms < Data.define(:tables)
    def outline(character, scale) = Outlines.of(tables).outline(glyph(character), scale)

    private def glyph(character) = glyphs(character).then { it.one? ? it.sum : raise(ArgumentError, "an outline is of 1 character, not #{it.size}") }

    private def glyphs(text) = CharacterMap.new(tables["cmap"]).glyphs(text)
  end
  private_constant :Letterforms
end
