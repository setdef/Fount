# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ClassRanges < Data.define(:bytes)
    def class_of(glyph) = RangeRecord.find(bytes, glyph)&.value || 0
  end
  private_constant :ClassRanges
end
