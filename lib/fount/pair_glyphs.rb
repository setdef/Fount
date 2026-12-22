# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PairGlyphs < Data.define(:bytes)
    def adjustment(pair) = covered(pair.first)&.then { set(it).adjustment(pair.last) }

    private def covered(glyph) = COVERAGE.of(bytes.table(2)).index(glyph)

    private def set(index) = PairSet.new(set_table(index), ValueFormats.at(bytes, 4))

    private def set_table(index) = bytes.table(10 + (2 * index))
  end
  private_constant :PairGlyphs
end
