# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphSearch < Data.define(:bytes, :count, :stride)
    def index(glyph) = position(glyph)&.then { it if glyph_at(it) == glyph }

    private def position(glyph) = (0...count).bsearch { glyph_at(it) >= glyph }

    private def glyph_at(index) = bytes.uint16_at(stride * index)
  end
  private_constant :GlyphSearch
end
