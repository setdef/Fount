# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class OS2Table < Data.define(:bytes)
    # The bits of fsSelection that say a face is italic, or oblique.
    SLANTED = 0x0201

    # The weight classes that the OpenType specification allows.
    WEIGHTS = (1..1000)

    def weight =
      # macOS's Apple Chancery has a weight class of 0, which tells nothing
      # about its weight.
      bytes.uint16_at(4).then { it if WEIGHTS.cover?(it) }

    # The weight class of a regular face.
    REGULAR_WEIGHT = 400

    # The width class of a face of normal width.
    NORMAL_WIDTH = 5

    def width = bytes.uint16_at(6)

    def italic? = (bytes.uint16_at(62) & SLANTED).positive?

    def x_height =
      # The heights are in versions 2 and later of the table.
      heights? ? bytes.int16_at(86) : 0

    def cap_height = heights? ? bytes.int16_at(88) : 0

    private def heights? = bytes.uint16_at(0) >= 2
  end
  private_constant :OS2Table
end
