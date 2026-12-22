# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphDrawing
    attr_reader :stack

    def initialize
      @stack = OperandStack.new
      @pen = Pen.new
      @hints = 0
    end

    def perform(operator) = PathOperators.perform(operator, stack.take, @pen)

    def hint =
      # A stem hint has two operands. An odd one is the glyph's width.
      @hints += stack.take.size / 2

    def mask_width =
      # A mask has a bit for each stem hint.
      (@hints + 7) / 8

    def contours = @pen.contours
  end
  private_constant :GlyphDrawing
end
