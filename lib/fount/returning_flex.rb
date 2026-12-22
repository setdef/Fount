# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ReturningFlex < Data.define(:operands)
    include PathOperands

    def strokes = [*displacements, finish].each_slice(3).to_a

    private def displacements = Displacement.pairs(first(10))

    private def finish = displacements.sum(Displacement.new(0, 0)).undone_but(operand(10))
  end
  private_constant :ReturningFlex
end
