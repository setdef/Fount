# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class RunLimit
    # How deep subroutines may nest, and how many bytes long a charstring or a
    # subroutine may be, by Adobe Technical Note 5177. The OpenType
    # specification gives CFF2 charstrings the same length.
    DEPTH = 10
    LENGTH = 65_535

    # How many bytes one glyph may run in all, which neither limits.
    # Subroutines that each call the next many times can stand for more code
    # than a computer could run in years, so each byte counts as often as it
    # runs. The size of the font is no part of the limit, since a crafted file
    # can be as large as its author likes.
    TOTAL = 655_350

    def initialize
      @left = TOTAL
      @depth = -1
    end

    def run(code)
      spend(code)
      @depth += 1
      raise Malformed, "a glyph's subroutines nest more than #{DEPTH} deep" if @depth > DEPTH

      yield code
      @depth -= 1
    end

    private def spend(code)
      length = code.bytesize
      raise Malformed, "a charstring or a subroutine is longer than #{LENGTH} bytes" if length > LENGTH

      @left -= length
      raise Malformed, "a glyph's program runs more than #{TOTAL} bytes" if @left.negative?
    end
  end
  private_constant :RunLimit
end
