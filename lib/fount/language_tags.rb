# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LanguageTags < Data.define(:table)
    def english?(index)
      index < count && tag(index).english?
    rescue Malformed
      # The count, the record, or the start of the strings is past the end of
      # the table, so the table doesn't have the tag.
      false
    end

    private def tag(index) = LanguageTag.new(record(index), storage)

    private def record(index) = table.from(first_place + (LanguageTag::SIZE * index))

    private def first_place = count_place + 2

    private def storage = table.table(4)

    private def count = (table.uint16_at(0) == 1) ? table.uint16_at(count_place) : 0

    # Version 1 counts its language-tag records after its name records.
    private def count_place = NameRecord.offset(table.uint16_at(2))
  end
  private_constant :LanguageTags
end
