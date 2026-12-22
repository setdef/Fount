# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CoveredRanges < Data.define(:bytes)
    def index(glyph) =
      # A range's value is the coverage index of its first glyph.
      RangeRecord.find(bytes, glyph)&.offset(glyph)
  end
  private_constant :CoveredRanges
end
