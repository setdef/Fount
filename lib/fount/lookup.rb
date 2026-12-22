# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Lookup < Data.define(:bytes)
    def pairs = PairLookup.new(subtables.select(&:pairs?).map(&:pairs))

    private def subtables = offsets.map { LookupSubtable.of(type, bytes.from(it)) }

    private def offsets = bytes.uint16s_at(6, bytes.uint16_at(4))

    private def type = bytes.uint16_at(0)
  end
  private_constant :Lookup
end
