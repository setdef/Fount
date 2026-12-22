# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LookupSubtable < Data.define(:type, :bytes)
    PAIR_POSITIONING = 2

    EXTENSION = 9

    def self.of(type, bytes) =
      # An extension subtable holds its lookup type, and its subtable at a
      # 32-bit offset from itself.
      (type == EXTENSION) ? new(bytes.uint16_at(2), bytes.from(bytes.uint32_at(4))) : new(type, bytes)

    def pairs? = type == PAIR_POSITIONING

    def pairs = PAIR_ADJUSTMENT.of(bytes)
  end
  private_constant :LookupSubtable
end
