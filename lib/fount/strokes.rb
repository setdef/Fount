# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Strokes < Data.define(:operands)
    include PathOperands

    def lines = drawn(2)

    def curves = drawn(6)

    def curves_and_line = before_last(2).curves + last(2).lines

    def lines_and_curve = before_last(6).lines + last(6).curves

    private def drawn(size) = groups(size).map { Displacement.pairs(it) }

    private def before_last(count) = with(operands: operands[...-count].to_a)

    private def last(count) = with(operands: operands.last(count))
  end
  private_constant :Strokes
end
