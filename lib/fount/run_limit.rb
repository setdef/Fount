# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class RunLimit
    # How deep subroutines may nest, and how many bytes long a charstring may
    # be, by Adobe Technical Note 5177.
    DEPTH = 10
    LENGTH = 65_535

    def initialize(size)
      # Subroutines that each call the next many times can stand for more code
      # than a computer could run in years. So each byte counts as often as it
      # runs, against the longest charstring and the size of the font.
      @left = LENGTH + size
      @depth = -1
    end

    def run(code)
      spend(code.bytesize)
      @depth += 1
      raise Malformed, "a glyph's subroutines nest more than #{DEPTH} deep" if @depth > DEPTH

      yield code
      @depth -= 1
    end

    private def spend(count)
      @left -= count
      raise Malformed, "a glyph's program runs out of proportion to its font" if @left.negative?
    end
  end
  private_constant :RunLimit
end
