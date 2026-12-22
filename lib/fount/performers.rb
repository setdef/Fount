# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Performers < Data.define(:drawing, :others)
    def self.of(drawing, others) = new(drawing, others.flat_map { |operators, performer| operators.map { [it, performer] } }.to_h)

    def perform(operator) = others.fetch(operator, drawing).perform(operator)
  end
  private_constant :Performers
end
