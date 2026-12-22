# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Arguments < Data.define(:bytes, :size, :signed, :unsigned)
    def self.in_words(bytes) = new(bytes, 4, "s>2", "n2")

    def self.in_bytes(bytes) = new(bytes, 2, "c2", "C2")

    def offset = unpack(signed)

    def numbers = unpack(unsigned)

    def following = bytes.from(size)

    private def unpack(format) = bytes.slice(0, size).unpack(format)
  end
  private_constant :Arguments
end
