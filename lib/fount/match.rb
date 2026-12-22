# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Match < Data.define(:numbers)
    def place(transform, contours, composition) = transform.onto(composition.point(numbers.first), matched(contours))

    private def matched(contours) = contours.flatten(1).fetch(numbers.last) { |number| raise Malformed, "a component has no point #{number} to match" }
  end
  private_constant :Match
end
