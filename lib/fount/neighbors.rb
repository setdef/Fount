# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Neighbors < Data.define(:points)
    def completed = [*implied, points.last]

    private def implied = points.none?(&:on_curve?) ? [halfway] : []

    private def halfway = Point.new(mean(&:x), mean(&:y), true)

    private def mean(&) = points.sum(&) / 2
  end
  private_constant :Neighbors
end
