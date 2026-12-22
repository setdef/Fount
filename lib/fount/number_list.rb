# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NumberList < Data.define(:bytes, :offset)
    def self.distinct(lists, table) = within(lists.uniq(&:start), table.size)

    def self.within(lists, size) =
      # A feature's list has 2 bytes for each lookup, and a lookup's for each
      # subtable, so a table whose lists overlap could stand for billions of
      # them. In the fonts that macOS and Windows come with, lists either
      # start in the same place or lie apart.
      (lists.sum(&:size) > size) ? raise(Malformed, "the lists of a glyph positioning table overlap") : lists

    private_class_method :within

    def start = bytes.start

    def size = 2 * (count + 1)

    def numbers = bytes.uint16s_at(offset + 2, count)

    private def count = bytes.uint16_at(offset)
  end
  private_constant :NumberList
end
