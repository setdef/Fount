# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Locations
    def range(glyph) =
      # A glyph's description runs to where the next glyph's starts, and a
      # glyph without an outline starts where the next one does.
      at(glyph)...at(glyph + 1)
  end
  private_constant :Locations
end
