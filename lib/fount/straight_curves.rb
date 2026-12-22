# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class StraightCurves < Data.define(:operands, :axis)
    include PathOperands

    def strokes = led? ? unled.leading(operand(0)) : leading(0)

    def leading(off) = curves.zip([off]).map { |curve, lead| curve.stroke(lead.to_i) }

    private def unled = with(operands: operands.drop(1))

    private def curves = groups(TangentCurve::SIZE).map { TangentCurve.new(it, [axis, axis]) }

    private def led? =
      # An operand more than the curves' comes first, and is how far off its
      # axis the first curve starts.
      operands.size.odd?
  end
  private_constant :StraightCurves
end
