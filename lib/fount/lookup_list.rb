# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LookupList < Data.define(:bytes)
    def pairs(index) = Lookup.new(lookup(index)).pairs

    private def lookup(index) = bytes.table(2 + (2 * index))
  end
  private_constant :LookupList
end
