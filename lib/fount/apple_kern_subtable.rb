# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class AppleKernSubtable < Data.define(:bytes)
    include KernSubtables

    # Of the coverage's high byte, its flags: vertical, cross-stream, and
    # variation. A subtable kerns lines when it has none of them.
    FLAGS = 0xE0

    def self.all(table) = new(table.from(8)).and_following(table.uint32_at(4))

    def kerning? = format.zero? && (coverage & FLAGS).zero?

    def pairs = KernPairs.new(bytes.from(8))

    def following = with(bytes: bytes.from(bytes.uint32_at(0)))

    private def format = bytes.uint16_at(4) & 0xFF

    private def coverage = bytes.uint16_at(4) >> 8
  end
  private_constant :AppleKernSubtable
end
