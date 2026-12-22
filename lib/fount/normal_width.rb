# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module NormalWidth
    def self.closest(listings)
      width = listings.map(&:width).min_by { rank(it) }
      listings.select { it.width == width }
    end

    def self.rank(width) =
      # CSS Fonts 4 tries, for normal width, narrower widths and then wider
      # ones, the nearest first in each group.
      [(width > OS2Table::NORMAL_WIDTH) ? 1 : 0, (width - OS2Table::NORMAL_WIDTH).abs]

    private_class_method :rank
  end
  private_constant :NormalWidth
end
