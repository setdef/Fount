# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GroupMapping < Data.define(:bytes)
    def glyph(code) = index(code)&.then { group(it).glyph(code) } || 0

    private def index(code) = (0...count).bsearch { group(it).finish >= code }

    private def group(index) = Group.new(bytes.from(16 + (Group::SIZE * index)))

    private def count = bytes.uint32_at(12)
  end
  private_constant :GroupMapping
end
