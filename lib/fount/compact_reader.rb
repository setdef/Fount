# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactReader < Data.define(:cursor, :forms)
    # The first byte of an operator of two bytes.
    ESCAPE = 12

    def each_operator(stack, &) = (step(cursor.byte, stack, &) while cursor.more?)

    private def step(first, stack) = forms.key?(first) ? stack.push(number(first)) : yield(operator(first))

    private def number(first) = forms.fetch(first).call(first, cursor)

    private def operator(first) = (first == ESCAPE) ? (256 * ESCAPE) + cursor.byte : first
  end
  private_constant :CompactReader
end
