# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Rearrangement < Data.define(:stack)
    OPERATORS = { 0x0C12 => :drop, 0x0C1B => :duplicate, 0x0C1C => :exchange, 0x0C1D => :index, 0x0C1E => :roll }.freeze

    def by_operator = OPERATORS.transform_values { self }

    def perform(operator) = __send__(OPERATORS.fetch(operator))

    private def drop = stack.pop

    private def duplicate = copy(0)

    private def exchange = push(stack.last(2).reverse)

    private def index =
      # A number below 0 stands for the last operand.
      copy([stack.whole, 0].max)

    private def copy(depth) = stack.push(stack.peek(depth))

    private def roll = turn(stack.whole)

    private def turn(places) = push(counted.rotate(-places))

    private def counted = stack.last(stack.whole)

    private def push(numbers) = numbers.each { stack.push(it) }
  end
  private_constant :Rearrangement
end
