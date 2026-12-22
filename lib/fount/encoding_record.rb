# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class EncodingRecord < Data.define(:table, :at)
    SIZE = 8

    # Windows' encodings of Unicode, platform 3's: its basic multilingual
    # plane, 1, and its full repertoire, 10.
    WINDOWS_UNICODE = [1, 10].freeze

    def self.all(table) = Array.new(table.uint16_at(2)) { new(table, 4 + (SIZE * it)) }

    def unicode? =
      # Every encoding of platform 0 is Unicode's.
      platform.zero? || windows_unicode?

    def subtable = Subtable.new(table.from(offset))

    private def windows_unicode? = platform == 3 && WINDOWS_UNICODE.include?(encoding)

    private def platform = table.uint16_at(at)

    private def encoding = table.uint16_at(at + 2)

    private def offset = table.uint32_at(at + 4)
  end
  private_constant :EncodingRecord
end
