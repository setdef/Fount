# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Segment < Data.define(:mapping, :index)
    def glyph(code) = (start..finish).cover?(code) ? mapped(code) : 0

    private def mapped(code) = range_offset.zero? ? shifted(code) : listed(code)

    private def listed(code) =
      # The range offset counts in bytes from where it is in the subtable to
      # the glyph ID of the segment's start, and a glyph ID of 0 is the
      # missing glyph, whatever the delta.
      present(mapping.glyph_id(index, listing(code)))

    private def listing(code) = range_offset + (2 * (code - start))

    private def present(glyph) = glyph.zero? ? 0 : shifted(glyph)

    private def shifted(code) = mapping.shifted(index, code)

    private def start = mapping.start(index)

    private def finish = mapping.finish(index)

    private def range_offset = mapping.range_offset(index)
  end
  private_constant :Segment
end
