# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TangentCurve < Data.define(:operands, :axes)
    include PathOperands

    # How many operands it has.
    SIZE = 4

    def stroke(lead = 0, tail = 0) = [along(0, lead), Displacement.new(operand(1), operand(2)), along(-1, tail)]

    private def along(place, off) = Displacement.public_send(axes.fetch(place), operand(place), off)
  end
  private_constant :TangentCurve
end
