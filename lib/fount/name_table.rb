# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameTable < Data.define(:bytes)
    def strings(*ids) = named(ids).sort_by { it.rank(ids) }.map { it.string(storage) }

    private def named(ids) = records.select { it.readable?(ids) }

    private def records = Array.new(bytes.uint16_at(2)) { NameRecord.at(bytes, it) }

    private def storage = bytes.table(4)
  end
  private_constant :NameTable
end
