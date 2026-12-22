# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Subtable < Data.define(:bytes)
    # The formats read, the one preferred first: format 12 maps Unicode's
    # full repertoire, and format 4 its basic multilingual plane.
    FORMATS = { 12 => GroupMapping, 4 => SegmentMapping }.freeze

    def readable? = FORMATS.key?(format)

    def rank =
      # A format that isn't read ranks after every format that is.
      FORMATS.keys.index(format) || FORMATS.size

    def mapping = FORMATS.fetch(format).new(bytes)

    private def format = bytes.uint16_at(0)
  end
  private_constant :Subtable
end
