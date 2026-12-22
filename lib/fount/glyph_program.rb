# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphProgram < Data.define(:subroutines, :limit, :stack, :hints, :performers)
    # How many operands endchar has when it composes an accented letter of two
    # others, as it may in programs from before OpenType.
    ACCENT = 4

    def self.of(subroutines, stack, performers) = new(subroutines, RunLimit.new, stack, StemHints.new, performers)

    def run(code) = catch(:finished) { follow(code) }

    def call(kind) = follow(subroutine(kind))

    def perform(operator) = performers.fetch(operator) { raise Malformed, "a glyph's program has an unknown operator, #{it}" }.perform(operator)

    def finish = (stack.take.size < ACCENT) ? throw(:finished) : raise(Unsupported, "the glyph is an accented letter composed as in a Type 1 font, which Fount doesn't read")

    private def follow(code) = limit.run(code) { CodeRun.new(self, Cursor.new(it)).steps }

    private def subroutine(kind) = subroutines.fetch(kind)[stack.whole]
  end
  private_constant :GlyphProgram
end
