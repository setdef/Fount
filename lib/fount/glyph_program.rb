# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphProgram < Data.define(:subroutines, :limit, :drawing, :performers)
    def contours(code)
      catch(:finished) { run(code) }
      drawing.contours
    end

    def call(kind) = run(subroutine(kind))

    def perform(operator) = performers.perform(operator)

    private def subroutine(kind) = subroutines.fetch(kind)[drawing.stack.whole]

    private def run(code) = limit.run(code) { CodeRun.new(self, Cursor.new(it)).steps }
  end
  private_constant :GlyphProgram
end
