# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Transform < Data.define(:x, :y)
    def self.of(rows) = new(Coordinate.of(rows.first), Coordinate.of(rows.last))

    def self.scale(factor) = of([[factor, 0.0], [0.0, factor]])

    def contours(contours) = contours.map { |points| points.map { point(it) } }

    def point(point) = Point.new(x.of(point), y.of(point), point.on_curve?)

    def moved(offset) = with(x: x.moved(offset.first), y: y.moved(offset.last))

    def onto(target, point) = with(x: x.onto(target.x, point), y: y.onto(target.y, point))

    def lengths = [length(&:across), length(&:up)]

    private def length = Math.hypot(yield(x), yield(y))
  end
  private_constant :Transform
end
