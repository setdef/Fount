# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TrueTypeOutlines < Data.define(:tables)
    def top(glyph) = glyphs.top(glyph)

    def outline(glyph, scale) = Outline.new(placed(glyph, Transform.scale(scale)).map { RecordedContour.new(it).contour }, :nonzero)

    def description(glyph) = glyphs.description(glyph).then { it.size.zero? ? EmptyGlyph.new : described(glyph, it) }

    private def placed(glyph, transform) = transform.contours(Assembly.of(self).contours(glyph))

    private def described(glyph, bytes) =
      # A composite glyph has a number of contours below 0.
      bytes.int16_at(0).negative? ? CompositeGlyph.new(bytes) : SimpleGlyph.new(bytes, metrics.bearing(glyph))

    private def glyphs = GlyphData.of(tables)

    private def metrics = HorizontalMetrics.of(tables)
  end
  private_constant :TrueTypeOutlines
end
