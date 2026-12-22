# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameStrings < Data.define(:records, :table)
    def all = (fit?(records) ? records : distinct).map { it.string(storage) }

    private def distinct = records.uniq(&:place).tap { raise Malformed, "a naming table's strings are longer than the table" unless fit?(it) }

    private def fit?(records) =
      # A record of 12 bytes can have a string of 65,535, so records whose
      # strings overlap could have gigabytes of them. In the fonts that macOS
      # and Windows come with, the strings of one name ID add up to less than
      # half of their table.
      records.sum(&:length) <= table.size

    private def storage = table.table(4)
  end
  private_constant :NameStrings
end
