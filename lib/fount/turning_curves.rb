# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TurningCurves < Data.define(:operands, :axes)
    include PathOperands

    def strokes = [curve.stroke(0, tail), *following]

    private def last? = operands.size <= TangentCurve::SIZE + 1

    private def curve = TangentCurve.new(operands.first(TangentCurve::SIZE), axes)

    private def following = last? ? [] : rest.strokes

    private def rest = with(operands: operands.drop(TangentCurve::SIZE), axes: axes.reverse)

    private def tail =
      # An operand more than the curves' comes last, and is how far off its
      # axis the last curve ends.
      last? ? operands.fetch(TangentCurve::SIZE, 0) : 0
  end
  private_constant :TurningCurves
end
