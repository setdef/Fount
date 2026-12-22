# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class OperandStack
    # The most operands that version 2 of the compact font format lets a
    # program have at once. Version 1 has a limit of 48.
    LIMIT = 513

    def initialize = @operands = []

    def push(operand) = (@operands.size < LIMIT) ? @operands.push(operand) : raise(Malformed, "a program has more than #{LIMIT} operands at once")

    def pop = @operands.pop || raise(Malformed, "a program lacks an operand")

    def take = @operands.shift(@operands.size)
  end
  private_constant :OperandStack
end
