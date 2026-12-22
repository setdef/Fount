# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class HorizontalMetrics < Data.define(:bytes, :count)
    def advances(glyphs) = glyphs.map { advance(it) }

    def advance(glyph) =
      # A glyph past the long metrics is as wide as the last of them.
      bytes.uint16_at(4 * [glyph, count - 1].min)
  end
  private_constant :HorizontalMetrics
end
