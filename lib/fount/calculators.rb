# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Calculators
    def self.on(stack, _shared) = { Arithmetic::OPERATORS => Arithmetic.new(stack), Rearrangement::OPERATORS.keys => Rearrangement.new(stack), Choices::OPERATORS.keys => Choices.new(stack), Storage::OPERATORS.keys => Storage.of(stack) }
  end
  private_constant :Calculators
end
