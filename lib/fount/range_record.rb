# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class RangeRecord < Data.define(:bytes)
    SIZE = 6

    def self.find(list, glyph) = index(list, glyph)&.then { at(list, it) }&.then { it if it.covers?(glyph) }

    def self.index(list, glyph) = (0...(list.uint16_at(2))).bsearch { at(list, it).finish >= glyph }

    def self.at(list, index) = new(list.from(4 + (SIZE * index)))

    def finish = bytes.uint16_at(2)

    def covers?(glyph) = (start..finish).cover?(glyph)

    def value = bytes.uint16_at(4)

    def offset(glyph) = value + glyph - start

    private def start = bytes.uint16_at(0)
  end
  private_constant :RangeRecord
end
