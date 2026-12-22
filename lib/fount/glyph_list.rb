# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GlyphList < Data.define(:bytes)
    def index(glyph) = search.index(glyph)

    private def search = GlyphSearch.new(bytes.from(4), bytes.uint16_at(2), 2)
  end
  private_constant :GlyphList
end
