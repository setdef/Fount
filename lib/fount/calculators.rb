# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Calculators
    def self.on(stack, _shared) = groups(stack).flat_map { it.by_operator.to_a }.to_h

    def self.groups(stack) = [Arithmetic.new(stack), Rearrangement.new(stack), Choices.new(stack), Storage.of(stack)]

    private_class_method :groups
  end
  private_constant :Calculators
end
