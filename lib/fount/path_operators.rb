# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module PathOperators
    MOVES = {
      4 => -> (operands) { Moves.new(operands).up },
      21 => -> (operands) { Moves.new(operands).both_ways },
      22 => -> (operands) { Moves.new(operands).across },
    }.freeze

    # How many operands of flex are part of the outline. The one after them
    # says how flat its curves must be before a rasterizer may draw them as a
    # line.
    FLEX = 12

    STROKES = {
      5 => -> (operands) { Strokes.new(operands).lines },
      6 => -> (operands) { TurningLines.new(operands, %i[across up]).strokes },
      7 => -> (operands) { TurningLines.new(operands, %i[up across]).strokes },
      8 => -> (operands) { Strokes.new(operands).curves },
      24 => -> (operands) { Strokes.new(operands).curves_and_line },
      25 => -> (operands) { Strokes.new(operands).lines_and_curve },
      26 => -> (operands) { StraightCurves.new(operands, :up).strokes },
      27 => -> (operands) { StraightCurves.new(operands, :across).strokes },
      30 => -> (operands) { TurningCurves.new(operands, %i[up across]).strokes },
      31 => -> (operands) { TurningCurves.new(operands, %i[across up]).strokes },
      0x0C22 => -> (operands) { LevelFlexes.new(operands).level },
      0x0C23 => -> (operands) { Strokes.new(operands.first(FLEX)).curves },
      0x0C24 => -> (operands) { LevelFlexes.new(operands).tilted },
      0x0C25 => -> (operands) { ReturningFlex.new(operands).strokes },
    }.freeze

    def self.perform(operator, operands, pen) = MOVES.key?(operator) ? pen.move(MOVES.fetch(operator).call(operands)) : pen.draw(strokes(operator).call(operands))

    def self.strokes(operator) = STROKES.fetch(operator) { raise Malformed, "a glyph's program has an unknown operator, #{it}" }

    private_class_method :strokes
  end
  private_constant :PathOperators
end
