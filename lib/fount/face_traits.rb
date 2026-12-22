# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceTraits < Data.define(:width, :weight, :style)
    def initialize(width: :normal, weight: 400, style: :normal) = super

    def closest(listings) = orders.reduce(listings) { |remaining, order| order.closest(remaining) }

    private def orders =
      # CSS Fonts 4 narrows a family by width, then by style, and only then
      # by weight.
      [WidthOrder.of(width), StyleOrder.of(style), WeightOrder.new(weight)]
  end
  private_constant :FaceTraits
end
