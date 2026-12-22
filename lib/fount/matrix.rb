# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Matrix < Data.define(:bytes, :cells)
    # Which of the numbers in a component's record is each of the four of
    # its transform, by the bit of its flags that says so: one number for
    # both axes, one for each, or all four.
    CELLS = { 0x0080 => [0, 1, 2, 3], 0x0040 => [0, nil, nil, 1], 0x0008 => [0, nil, nil, 0] }.freeze

    # A 2.14 fixed-point number counts in 16384ths.
    ONE = 16384.0

    def self.of(bits, bytes) = new(bytes, CELLS.filter_map { |bit, cells| cells if bits.anybits?(bit) }.first.to_a)

    def following = bytes.from(2 * count)

    def transform = cells.empty? ? Transform.scale(1.0) : Transform.of(rows)

    private def count = cells.compact.uniq.size

    # The numbers come axis by axis, where each axis goes, and a coordinate
    # takes one from each.
    private def rows = numbers.each_slice(2).to_a.transpose

    private def numbers = cells.map { it ? number(it) : 0.0 }

    private def number(index) = bytes.int16_at(2 * index) / ONE
  end
  private_constant :Matrix
end
