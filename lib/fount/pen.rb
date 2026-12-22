# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Pen
    def initialize
      @at = Displacement.new(0, 0)
      @contours = [[@at.on_curve]]
    end

    def move(displacement) = @contours << [advance(displacement).on_curve]

    def draw(strokes) = strokes.each { @contours.last.concat(points(it)) }

    def contours = @contours.map { DrawnContour.new(it) }.reject(&:empty?).map(&:points)

    private def points(stroke) = [*stroke.map { advance(it).off_curve }[...-1].to_a, @at.on_curve]

    private def advance(displacement) = @at += displacement
  end
  private_constant :Pen
end
