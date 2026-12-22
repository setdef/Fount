# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactDictionary < Data.define(:entries)
    # A real number is written in digits of 4 bits, up to one of 15. None of
    # the entries that Fount reads has one, so its digits are skipped.
    REAL = -> (_, cursor) { 0.tap { nil until cursor.byte.digits(16).include?(15) } }

    FORMS = { **NumberForms::SHARED, 29 => -> (_, cursor) { cursor.long }, 30 => REAL }.freeze

    def self.read(code) = new(entries(CompactReader.new(Cursor.new(code), FORMS), OperandStack.new))

    def self.entries(reader, stack) = Hash.new.tap { |entries| reader.each_operator(stack) { entries[it] = stack.take } }

    def key?(operator) = entries.key?(operator)

    def offset(operator) = offsets(operator, 1).sum

    def offsets(operator, count) = valid(operator, count).tap { raise Malformed, "a dictionary doesn't say where a part of its font is" if it.size < count }

    private def valid(operator, count) = operands(operator).last(count).reject(&:negative?)

    private def operands(operator) = entries.fetch(operator, []).map(&:to_i)
  end
  private_constant :CompactDictionary
end
