# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Storage < Data.define(:stack, :numbers)
    OPERATORS = { 0x0C14 => :put, 0x0C15 => :get }.freeze

    # The places a program may store its numbers in.
    PLACES = 0..31

    def self.of(stack) = new(stack, PLACES.map { 0 })

    def by_operator = OPERATORS.transform_values { self }

    def perform(operator) = __send__(OPERATORS.fetch(operator))

    private def put = place.then { numbers[it] = stack.pop }

    private def get = stack.push(numbers.fetch(place))

    private def place = stack.whole.tap { raise Malformed, "a glyph's program can't store a number at #{it}" unless PLACES.cover?(it) }
  end
  private_constant :Storage
end
