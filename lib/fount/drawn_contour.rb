# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class DrawnContour < Data.define(:drawn)
    def empty? =
      # A move without a line or a curve after it draws nothing.
      drawn.one?

    def points =
      # A program may draw all the way back to where the contour starts, which
      # gives its first point again.
      closed? ? drawn[...-1].to_a : drawn

    private def closed? = drawn.first == drawn.last
  end
  private_constant :DrawnContour
end
