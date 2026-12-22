# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class IndexedObjects < Data.define(:bytes, :count)
    OFFSET_WIDTHS = 1..4

    def [](number) = bytes.slice(start(number), length(number))

    def finish =
      # An index without objects doesn't have offsets either.
      count.zero? ? 0 : start(count)

    private def length(number) = offsets.gap(number).tap { raise Malformed, "object #{number} of an index ends before it starts" if it.negative? }

    private def start(number) =
      # Offsets count from the last byte of the offsets, so that of the first
      # object is 1.
      last_byte + offsets[number]

    private def last_byte = offset_width * (count + 1)

    private def offsets = UnsignedNumbers.new(bytes.from(1), offset_width)

    private def offset_width = stated_width.tap { raise Malformed, "an index has offsets of #{it} bytes" unless OFFSET_WIDTHS.cover?(it) }

    private def stated_width = UnsignedNumbers.new(bytes, 1)[0]
  end
  private_constant :IndexedObjects
end
