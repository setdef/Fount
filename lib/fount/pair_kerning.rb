# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PairKerning < Data.define(:lookups)
    def adjustments(glyphs) =
      # Each lookup adjusts the glyphs as the lookups before it left them, in
      # the order of the lookup list.
      lookups.reduce(Array.new(glyphs.size, 0)) { |adjusted, lookup| lookup.apply(glyphs, adjusted) }
  end
  private_constant :PairKerning
end
