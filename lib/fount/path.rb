# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Path < Data.define(:points)
    def contour = Contour.new(points, segments)

    def segments = joined(ends.each)

    private def joined(following) = stretches.map { Stretch.new(it, following.next).segment }

    private def stretches = points.slice_before(&:on_curve?).to_a

    private def ends = points.select(&:on_curve?).rotate
  end
  private_constant :Path
end
