# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module PathOperands
    def operand(place) = operands.fetch(place) { misnumbered }

    def first(count) = Array.new(count) { operand(it) }

    def groups(size) = grouped?(size) ? operands.each_slice(size).to_a : misnumbered

    private def grouped?(size) = !operands.empty? && left_over(size).zero?

    private def left_over(size) = operands.size % size

    private def misnumbered = raise(Malformed, "a path operator has the wrong number of operands")
  end
  private_constant :PathOperands
end
