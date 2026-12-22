# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class WidthOrder < Data.define(:width)
    include Narrowing

    # CSS's keywords for a width, narrowest first, stand for the width
    # classes 1 to 9 of the OS/2 table.
    WIDTHS = %i[ultra_condensed extra_condensed condensed semi_condensed normal semi_expanded expanded extra_expanded ultra_expanded].each.with_index(1).to_h.freeze

    def self.of(width) = new(WIDTHS.fetch(width))

    def self.keyword(width_class) = WIDTHS.invert.fetch(width_class.clamp(1, WIDTHS.size))

    private def rank(listing) =
      # CSS Fonts 4 orders the widths to try. For a width up to normal, they
      # are narrower widths and then wider ones, and for a wider width, wider
      # widths and then narrower ones. Nearer widths come first in each group.
      listing.width.then { [beyond?(it) ? 1 : 0, (it - width).abs] }

    # Whether the candidate is among the widths tried last.
    private def beyond?(candidate) = (width > OS2Table::NORMAL_WIDTH) ? candidate < width : candidate > width
  end
  private_constant :WidthOrder
end
