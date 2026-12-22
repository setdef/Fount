# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Assembly < Data.define(:outlines, :assembled, :depth)
    # How deep Core Text follows glyphs composed of composed glyphs. The
    # OpenType specification doesn't set a depth, and a glyph composed of
    # itself has no end.
    DEEPEST = 16

    def self.of(outlines) = new(outlines, {}, 0)

    def contours(glyph) =
      # Each glyph is read once, however many components use it, so that an
      # outline can't take more readings than its font file has glyphs.
      assembled.fetch(glyph) { assembled[glyph] = description(glyph).contours(deeper) }

    private def description(glyph) = (depth > DEEPEST) ? too_deep(glyph) : outlines.description(glyph)

    private def too_deep(glyph) = raise(Malformed, "glyph #{glyph} is a component more than #{DEEPEST} glyphs deep")

    private def deeper = with(depth: depth + 1)
  end
  private_constant :Assembly
end
