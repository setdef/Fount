# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ValueFormats < Data.define(:first, :second)
    def self.at(bytes, offset) = new(ValueFormat.new(bytes.uint16_at(offset)), ValueFormat.new(bytes.uint16_at(offset + 2)))

    def size = first.size + second.size

    def first_advance(bytes, at) =
      # A pair's value records lie one after the other, the first glyph's
      # first, each as its value format lays it out.
      first.advance(bytes, at)

    def second_advance(bytes, at) = second.advance(bytes, at + first.size)

    def whole? =
      # A pair whose second glyph's record holds values is set whole.
      second.moves?
  end
  private_constant :ValueFormats
end
