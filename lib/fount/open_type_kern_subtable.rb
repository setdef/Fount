# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class OpenTypeKernSubtable < Data.define(:bytes)
    include KernSubtables

    # Of the coverage's low byte, its flags: horizontal, minimum, and
    # cross-stream. A subtable kerns lines when it is horizontal alone.
    FLAGS = 0x07

    HORIZONTAL = 0x01

    def self.all(table) = new(table.from(4)).and_following(table.uint16_at(2))

    def kerning? = format.zero? && (coverage & FLAGS) == HORIZONTAL

    def pairs = KernPairs.new(bytes.from(6))

    def following = with(bytes: bytes.from(size))

    private def size =
      # A format 0 subtable of more than 10,921 pairs is longer than its
      # 16-bit length can say, as Avenir Next's are, so its length comes
      # from its count of pairs.
      format.zero? ? counted : stated

    private def counted = 6 + pairs.size

    private def stated = bytes.uint16_at(2)

    private def format = bytes.uint16_at(4) >> 8

    private def coverage = bytes.uint16_at(4) & 0xFF
  end
  private_constant :OpenTypeKernSubtable
end
