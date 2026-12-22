# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Arithmetic < Data.define(:stack)
    ONE = FixedNumbers::ONE

    # A product of two numbers with 16 bits of fraction has 32, and a quotient
    # or a square root loses 16, so each is put right by ONE.
    ON_ONE = {
      0x0C05 => -> (number) { number.zero? ? ONE : 0 },
      0x0C09 => -> (number) { [number, -number].max },
      0x0C0E => -> (number) { 0 - number },
      0x0C1A => -> (number) { Integer.sqrt(number * ONE) },
    }.freeze

    ON_TWO = {
      0x0C03 => -> (first, second) { (first * second).zero? ? 0 : ONE },
      0x0C04 => -> (first, second) { (first | second).zero? ? 0 : ONE },
      0x0C0A => -> (first, second) { first + second },
      0x0C0B => -> (first, second) { first - second },
      0x0C0C => -> (first, second) { first * ONE / second },
      0x0C0F => -> (first, second) { (first == second) ? ONE : 0 },
      0x0C18 => -> (first, second) { first * second / ONE },
    }.freeze

    def by_operator = [*ON_ONE.keys, *ON_TWO.keys].to_h { [it, self] }

    def perform(operator)
      stack.push(result(operator, stack.pop))
    rescue ZeroDivisionError, Math::DomainError
      raise Malformed, "a glyph's program divides by 0, or takes the square root of a number below 0"
    end

    private def result(operator, last) = ON_ONE.key?(operator) ? ON_ONE.fetch(operator).call(last) : of_two(operator, last)

    private def of_two(operator, second) = ON_TWO.fetch(operator).call(stack.pop, second)
  end
  private_constant :Arithmetic
end
