# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameTable < Data.define(:bytes)
    def strings(*ids) = ranked(ids).map { it.string(storage) }

    private def ranked(ids) =
      # sort_by may reorder records that rank alike, so each one's place in
      # the table ranks it too.
      named(ids).sort_by.with_index { |record, place| [record.rank(ids), place] }

    private def named(ids) = records.select { it.readable?(ids) }

    private def records = Array.new(bytes.uint16_at(2)) { NameRecord.at(bytes, it) }

    private def storage = bytes.table(4)
  end
  private_constant :NameTable
end
