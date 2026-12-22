# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Font < Data.define(:measures, :compositor, :letterforms)
    private_class_method :new, :[]
    private :measures, :compositor, :letterforms

    def em = measures.em

    def ascent = measures.ascent

    def descent = measures.descent

    def line_gap = measures.line_gap

    def cap_height = measures.cap_height

    def x_height = measures.x_height

    def width(text) = compositor.run(text).width(measures.scale)

    def outline(character) = letterforms.outline(character, measures.scale)
  end
end
