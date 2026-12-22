# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ValueFormat < Data.define(:flags)
    # The flags of a value record's horizontal and vertical placements,
    # the fields before its horizontal advance in the record.
    PLACEMENTS = 0x0003

    ADVANCE = 0x0004

    def size = 2 * flags.digits(2).count(1)

    def moves? = flags.positive?

    def advance(bytes, at) = advances? ? bytes.int16_at(at + placements) : 0

    private def advances? = (flags & ADVANCE).positive?

    private def placements = 2 * placed.digits(2).count(1)

    private def placed = flags & PLACEMENTS
  end
  private_constant :ValueFormat
end
