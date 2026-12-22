# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class HorizontalHeader < Data.define(:bytes)
    def ascender = bytes.int16_at(4)

    def descender = bytes.int16_at(6)

    def line_gap = bytes.int16_at(8)

    def metric_count = bytes.uint16_at(34)
  end
  private_constant :HorizontalHeader
end
