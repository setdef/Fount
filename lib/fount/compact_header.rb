# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactHeader < Data.define(:bytes, :version)
    def size = readable? ? numbers[2] : raise(Malformed, "a compact font isn't of version #{version}")

    private def readable? = numbers[0] == version

    private def numbers = UnsignedNumbers.new(bytes, 1)
  end
  private_constant :CompactHeader
end
