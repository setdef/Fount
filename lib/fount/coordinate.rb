# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Coordinate < Data.define(:across, :up, :shift)
    def self.of(parts) = new(parts.first, parts.last, 0)

    def of(point) = turned(point) + shift

    def moved(distance) = with(shift: distance)

    def onto(target, point) = moved(target - turned(point))

    private def turned(point) = from_x(point.x) + from_y(point.y)

    private def from_x(distance) = across * distance

    private def from_y(distance) = up * distance
  end
  private_constant :Coordinate
end
