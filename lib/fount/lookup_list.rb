# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LookupList < Data.define(:bytes)
    def pairs(indices) = read(indices.map { lookup(it) })

    private def read(lookups) = shared(lookups).then { |pairs| lookups.map { pairs.fetch(it.start) } }

    private def shared(lookups) = NumberList.distinct(lookups, bytes).to_h { [it.start, it.pairs] }

    private def lookup(index) = Lookup.new(bytes.table(2 + (2 * index)))
  end
  private_constant :LookupList
end
