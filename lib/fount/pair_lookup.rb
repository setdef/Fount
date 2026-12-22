# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PairLookup
    attr_reader :subtables

    def initialize(subtables)
      @subtables = subtables
      @adjustments = {}
    end

    def apply(glyphs, adjustments) = adjustments.dup.tap { |adjusted| pass(glyphs, adjusted) }

    private def pass(glyphs, adjusted) =
      # The next pair the lookup tries starts at the second glyph of the
      # pair before, unless that pair was set whole.
      glyphs.each_cons(2).with_index.reduce(false) { |whole, (pair, index)| whole ? false : adjustment(pair).add(adjusted, index) }

    private def adjustment(pair) = @adjustments.fetch(pair) { @adjustments[pair] = first_adjustment(pair) }

    private def first_adjustment(pair) =
      # The first subtable with an adjustment for a pair gives it.
      subtables.lazy.filter_map { it.adjustment(pair) }.first || Adjustment::NONE
  end
  private_constant :PairLookup
end
