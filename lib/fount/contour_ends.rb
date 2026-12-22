# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ContourEnds < Data.define(:points)
    def self.read(bytes, count) = of(bytes.uint16s_at(0, count))

    def self.of(points) = (points.sort == points) ? new(points) : raise(Malformed, "a glyph's contours end out of order")

    def count = points.last.to_i + 1

    def contours(recorded) =
      # A contour that ends where the one before it does has no points.
      ranges.map { recorded[it].to_a }.reject(&:empty?)

    private def ranges = bounds.map { Range.new(it.first + 1, it.last) }

    private def bounds = [-1, *points].each_cons(2).to_a
  end
  private_constant :ContourEnds
end
