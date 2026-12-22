# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Pen
    def initialize
      @at = Displacement.new(0, 0)
      @contours = [[[@at]]]
    end

    def move(displacement) = @contours << [[advance(displacement)]]

    def draw(strokes) = strokes.each { |stroke| @contours.last << stroke.map { advance(it) } }

    def contours =
      # A move without a line or a curve after it draws nothing.
      @contours.reject(&:one?)

    private def advance(displacement) = @at += displacement
  end
  private_constant :Pen
end
