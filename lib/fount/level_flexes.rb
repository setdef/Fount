# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LevelFlexes < Data.define(:operands)
    include PathOperands

    # Each operand that an operator leaves out is put in its place: the 0 of a
    # level tangent, or what takes the curves back down.
    def level = with(operands: undoing_rise.insert(1, 0)).tilted

    def tilted = Strokes.new([*level_at_joint, back_down]).curves

    private def undoing_rise = first(7).insert(6, -operand(2))

    private def level_at_joint = first(9).insert(5, 0).insert(7, 0)

    private def back_down = -[1, 3, 7].sum { operand(it) }
  end
  private_constant :LevelFlexes
end
