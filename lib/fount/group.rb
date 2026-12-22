# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Group < Data.define(:bytes)
    SIZE = 12

    def finish = bytes.uint32_at(4)

    def glyph(code) = (start..finish).cover?(code) ? first + code - start : 0

    private def start = bytes.uint32_at(0)

    private def first = bytes.uint32_at(8)
  end
  private_constant :Group
end
