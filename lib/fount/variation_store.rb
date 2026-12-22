# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class VariationStore < Data.define(:bytes)
    # The operator of a top dictionary that says where the store is, after its
    # length.
    STORE = 24

    LENGTH_WIDTH = 2

    # The store of a font without variations, with no list of regions.
    NONE = new(Bytes.of("\0" * 8))

    def self.of(font) = font.dictionary.key?(STORE) ? new(stored(font)) : NONE

    def self.stored(font) = font.bytes.from(font.dictionary.offset(STORE) + LENGTH_WIDTH)

    private_class_method :stored

    def regions(index) = holds?(index) ? list(index).uint16_at(4) : raise(Malformed, "a variation store has no list of regions #{index}")

    private def holds?(index) = (0...count).cover?(index)

    private def count = bytes.uint16_at(6)

    private def list(index) = bytes.from(offsets[index])

    private def offsets = UnsignedNumbers.new(bytes.from(8), 4)
  end
  private_constant :VariationStore
end
