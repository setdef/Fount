# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactOutlines < Data.define(:glyphs)
    def top(glyph) =
      # A glyph's bounds contain its control points, as the OpenType
      # specification defines them, and are in whole design units.
      heights(glyph).max.to_i.ceildiv(FixedNumbers::ONE)

    def outline(_glyph, _scale) = raise(Unsupported, "Fount measures the face's CFF outlines, and doesn't give them")

    private def heights(glyph) = glyphs.contours(glyph).flatten.map(&:up)
  end
  private_constant :CompactOutlines
end
