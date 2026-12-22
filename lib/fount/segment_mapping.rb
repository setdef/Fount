# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class SegmentMapping < Data.define(:bytes)
    def glyph(code) = Segment.new(self, index(code)).glyph(code)

    def finish(index) = bytes.uint16_at(14 + (2 * index))

    def start(index) = column(1, index)

    def shifted(index, code) =
      # The delta is a signed number, added modulo 65536, so reading it as
      # unsigned gives the same sum.
      (code + column(2, index)) & 0xFFFF

    def range_offset(index) = column(3, index)

    def glyph_id(index, offset) = bytes.uint16_at(cell(3, index) + offset)

    private def index(code) =
      # The last segment ends at 0xFFFF, so only a code past it, which a
      # segment can't map, finds none.
      (0...count).bsearch { finish(it) >= code } || 0

    private def column(number, index) = bytes.uint16_at(cell(number, index))

    private def cell(number, index) =
      # The starts, deltas, and range offsets are arrays parallel to the
      # ends, each +stride+ bytes long, which follow the subtable's 14-byte
      # header and the ends after 2 bytes of padding.
      16 + (number * stride) + (2 * index)

    private def count = stride / 2

    private def stride = bytes.uint16_at(6)
  end
  private_constant :SegmentMapping
end
