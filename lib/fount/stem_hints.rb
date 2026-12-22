# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class StemHints
    def initialize = @count = 0

    def declare(operands) =
      # A stem hint has two operands. An odd one is the glyph's width.
      @count += operands.size / 2

    def mask_width =
      # A mask has a bit for each stem hint.
      (@count + 7) / 8
  end
  private_constant :StemHints
end
