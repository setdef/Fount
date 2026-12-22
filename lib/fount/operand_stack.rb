# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class OperandStack
    # The most operands that version 2 of the compact font format lets a
    # program have at once. Version 1 has a limit of 48.
    LIMIT = 513

    # The numbers of 32 bits, the longest that a dictionary or a charstring
    # has.
    NUMBERS = -0x80000000..0x7FFFFFFF

    def initialize = @operands = []

    def push(operand)
      raise Malformed, "a program has more than #{LIMIT} operands at once" if @operands.size == LIMIT
      raise Malformed, "a program calculates a number of more than 32 bits" unless NUMBERS.cover?(operand)

      @operands.push(operand)
    end

    def pop = @operands.pop || raise(Malformed, "a program lacks an operand")

    def whole = pop / FixedNumbers::ONE

    def last(count) = count.between?(0, @operands.size) ? @operands.pop(count) : raise(Malformed, "a program lacks an operand")

    def peek(depth) = @operands.fetch(-1 - depth) { raise Malformed, "a program lacks an operand" }

    def take = @operands.shift(@operands.size)
  end
  private_constant :OperandStack
end
