# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Moves < Data.define(:operands)
    include PathOperands

    # The first operator of a charstring may have the glyph's width before its
    # operands, so a move counts its operands from the last.
    def across = Displacement.across(operand(-1))

    def up = Displacement.up(operand(-1))

    def both_ways = Displacement.new(operand(-2), operand(-1))
  end
  private_constant :Moves
end
