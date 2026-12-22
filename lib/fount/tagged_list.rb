# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TaggedList < Data.define(:bytes)
    RECORD = 6

    def find(tag) = (0...count).find { tag_at(it) == tag }&.then { table_at(it) }

    def tag_at(index) = bytes.tag(2 + (RECORD * index))

    def table_at(index) = bytes.table(6 + (RECORD * index))

    private def count = bytes.uint16_at(0)
  end
  private_constant :TaggedList
end
