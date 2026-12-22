# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Lookup < Data.define(:bytes)
    def pairs = PairLookup.new(subtables.select(&:pairs?).map(&:pairs))

    def start = subtable_list.start

    def size = subtable_list.size

    private def subtables = offsets.map { LookupSubtable.of(type, bytes.from(it)) }

    private def offsets = subtable_list.numbers.uniq

    private def subtable_list = NumberList.new(bytes, 4)

    private def type = bytes.uint16_at(0)
  end
  private_constant :Lookup
end
