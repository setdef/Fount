# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactOutlines < Data.define(:glyphs, :fill_rule)
    def top(glyph)
      # A glyph's bounds contain its control points, as the OpenType
      # specification defines them, and are in whole design units.
      heights(glyph).max.to_i.ceildiv(FixedNumbers::ONE)
    rescue Unsupported
      0
    end

    def outline(glyph, scale) = Outline.new(contours(glyph, Transform.scale(scale / FixedNumbers::ONE)), fill_rule)

    private def contours(glyph, transform) = transform.contours(drawn(glyph)).map { Path.new(it).contour }

    private def drawn(glyph) = glyphs.contours(glyph).map { DrawnContour.new(it).points }

    private def heights(glyph) = glyphs.contours(glyph).flatten.map(&:up)
  end
  private_constant :CompactOutlines
end
