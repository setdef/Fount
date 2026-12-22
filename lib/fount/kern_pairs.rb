# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class KernPairs < Data.define(:bytes)
    def size = 8 + (6 * count)

    def value(pair) =
      # The pairs are sorted by their left and right glyphs as one 32-bit
      # number, the left glyph its high half.
      found(pair.inject(0) { |key, glyph| (key << 16) | glyph })

    private def found(key) = index(key).then { |at| (at && key_at(at) == key) ? value_at(at) : 0 }

    private def index(key) = (0...count).bsearch { key_at(it) >= key }

    private def key_at(index) = bytes.uint32_at(8 + (6 * index))

    private def value_at(index) = bytes.int16_at(12 + (6 * index))

    private def count = bytes.uint16_at(0)
  end
  private_constant :KernPairs
end
