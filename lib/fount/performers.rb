# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Performers < Data.define(:drawing, :others)
    def self.of(drawing) = new(drawing, by_operator(others(drawing.stack)))

    def self.others(stack) = { Arithmetic::OPERATORS => Arithmetic.new(stack), Rearrangement::OPERATORS.keys => Rearrangement.new(stack), Choices::OPERATORS.keys => Choices.new(stack), Storage::OPERATORS.keys => Storage.of(stack) }

    def self.by_operator(performers) = performers.flat_map { |operators, performer| operators.map { [it, performer] } }.to_h

    private_class_method :others, :by_operator

    def perform(operator) = others.fetch(operator, drawing).perform(operator)
  end
  private_constant :Performers
end
