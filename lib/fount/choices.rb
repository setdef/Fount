# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Choices < Data.define(:stack)
    OPERATORS = { 0x0C16 => :of_two, 0x0C17 => :random }.freeze

    def by_operator = OPERATORS.transform_values { self }

    def perform(operator) = stack.push(__send__(OPERATORS.fetch(operator)))

    private def of_two = ordered? ? pair.fetch(0) : pair.fetch(1)

    private def ordered? = pair.then { it == it.sort }

    private def pair = stack.last(2)

    private def random =
      # Any number above 0 and up to 1 will do, and the same one each time
      # gives a glyph the same outline each time.
      FixedNumbers::ONE
  end
  private_constant :Choices
end
