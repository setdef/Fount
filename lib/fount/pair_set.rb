# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PairSet < Data.define(:bytes, :formats)
    def adjustment(second) = search.index(second)&.then { values(it).adjustment }

    private def values(index) =
      # Each record is its second glyph and then its values.
      Values.new(records, record(index) + 2, formats)

    private def record(index) = stride * index

    private def search = GlyphSearch.new(records, bytes.uint16_at(0), stride)

    private def records = bytes.from(2)

    private def stride = 2 + formats.size
  end
  private_constant :PairSet
end
