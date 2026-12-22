# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphProgram < Data.define(:subroutines, :limit, :drawing)
    def self.of(subroutines, limit) = new(subroutines, limit, GlyphDrawing.new)

    def contours(code)
      catch(:finished) { run(code) }
      drawing.contours
    end

    def call(kind) = run(subroutines.fetch(kind)[number])

    private def run(code) = limit.run(code) { CodeRun.new(self, Cursor.new(it)).steps }

    private def number = drawing.stack.pop / FixedNumbers::ONE
  end
  private_constant :GlyphProgram
end
