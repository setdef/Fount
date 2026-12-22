# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Blending
    OPERATORS = { 15 => :select, 16 => :blend }.freeze

    def self.on(stack, shared) = new(stack, VariationStore.of(shared.font), shared.variation).by_operator

    def initialize(stack, store, index)
      @stack = stack
      @store = store
      @index = index
    end

    def by_operator = OPERATORS.transform_values { self }

    def perform(operator) = __send__(OPERATORS.fetch(operator))

    private def select = @index = @stack.whole

    private def blend =
      # The operands are the numbers of the default instance, how much each
      # changes in each region, and how many of those numbers there are. The
      # default instance is outside every region.
      @stack.last(@stack.whole * @store.regions(@index))
  end
  private_constant :Blending
end
