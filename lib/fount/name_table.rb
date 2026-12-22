# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameTable < Data.define(:bytes)
    def strings(*ids) = ranked(ids).group_by(&:id).transform_values { |records| records.map { it.string(storage) } }

    private def ranked(ids) =
      # sort_by may reorder records that rank alike, so each one's place in
      # the table ranks it too.
      named(ids).sort_by.with_index { |record, place| [record.rank, place] }

    private def named(ids) = records(ids).select(&:readable?)

    private def records(ids) =
      # Only the records of those IDs are made, since a face has hundreds of
      # others, and listing the faces of a system's fonts reads each face's
      # names.
      places(ids).map { NameRecord.at(bytes, it) }

    private def places(ids) = (0...count).select { ids.include?(NameRecord.id_at(bytes, it)) }

    private def count = bytes.uint16_at(2)

    private def storage = bytes.table(4)
  end
  private_constant :NameTable
end
