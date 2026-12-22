# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Composition
    # A maximum profile table, 'maxp', counts the points of a face's
    # largest composite glyph in 16 bits, so a sound font file can't
    # compose a glyph of more.
    LIMIT = 65535

    attr_reader :contours

    def initialize
      @contours = []
      @points = []
    end

    def add(component, assembly) = place(component.contours(assembly.contours(component.glyph), self))

    def point(number) = @points.fetch(number) { raise Malformed, "a component is matched to point #{number} of its glyph, which has #{@points.size} so far" }

    private def place(contours)
      @contours.concat(contours)
      @points.concat(*contours)
      raise Malformed, "a glyph is composed of more than #{LIMIT} points" if @points.size > LIMIT
    end
  end
  private_constant :Composition
end
