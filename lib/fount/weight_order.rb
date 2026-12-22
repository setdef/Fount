# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class WeightOrder < Data.define(:weight)
    def closest(listings)
      nearest = listings.map(&:weight).min_by { rank(it) }
      listings.select { it.weight == nearest }
    end

    private def rank(candidate) =
      # CSS Fonts 4 orders the weights to try. For a weight from 400 to 500,
      # they are heavier weights up to 500, then lighter ones, then those
      # heavier than 500; for a lighter weight, lighter weights and then
      # heavier ones; and for a heavier weight, heavier weights and then
      # lighter ones. Nearer weights come first in each group.
      [tier(candidate), (candidate - weight).abs]

    private def tier(candidate) = tiers.index { it.cover?(candidate) } || tiers.size

    private def tiers = (400..500).cover?(weight) ? middle : outer

    private def middle = [weight..500, 0..weight, 500..]

    private def outer = (weight < 400) ? [0..weight, weight..] : [weight.., 0..weight]
  end
  private_constant :WeightOrder
end
