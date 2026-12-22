# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class UnsignedNumbers < Data.define(:bytes, :width)
    def [](index) = packed(index).unpack1("H*").to_s.hex

    def gap(index) = self[index + 1] - self[index]

    private def packed(index) = bytes.slice(width * index, width)
  end
  private_constant :UnsignedNumbers
end
