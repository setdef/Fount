# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class RecordedContour < Data.define(:points)
    def contour = Contour.new(points, Path.new(path).segments)

    private def path = complete.first.on_curve? ? complete : complete.rotate(-1)

    private def complete = pairs.flat_map { Neighbors.new(it).completed }

    private def pairs = [points.last, *points].each_cons(2).to_a
  end
  private_constant :RecordedContour
end
