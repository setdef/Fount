# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphDrawing
    attr_reader :stack, :hints

    # How many operands endchar has after it composes an accented letter of two
    # others, as programs from before OpenType may.
    ACCENT = 4

    def initialize
      @stack = OperandStack.new
      @pen = Pen.new
      @hints = StemHints.new
    end

    def perform(operator) = PathOperators.perform(operator, stack.take, @pen)

    def finish = (stack.take.size < ACCENT) ? throw(:finished) : raise(Unsupported, "the glyph is an accented letter composed as in a Type 1 font, which Fount doesn't read")

    def contours = @pen.contours
  end
  private_constant :GlyphDrawing
end
