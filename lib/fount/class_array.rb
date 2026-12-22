# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ClassArray < Data.define(:bytes)
    def class_of(glyph) = (first...(first + count)).cover?(glyph) ? listed(glyph) : 0

    private def listed(glyph) = classes.uint16_at(2 * (glyph - first))

    private def classes = bytes.from(6)

    private def first = bytes.uint16_at(2)

    private def count = bytes.uint16_at(4)
  end
  private_constant :ClassArray
end
