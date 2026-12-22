# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ComponentFlags < Data.define(:bits)
    WORDS = 0x0001

    OFFSET = 0x0002

    MORE = 0x0020

    SCALED = 0x0800

    UNSCALED = 0x1000

    def more? = bits.anybits?(MORE)

    def arguments(bytes) = bits.anybits?(WORDS) ? Arguments.in_words(bytes) : Arguments.in_bytes(bytes)

    def placement(arguments) = bits.anybits?(OFFSET) ? Offset.new(arguments.offset, scaled?) : Match.new(arguments.numbers)

    def matrix(bytes) = Matrix.of(bits, bytes)

    private def scaled? =
      # A font file that says an offset is both scaled and not is wrong,
      # and its offset isn't scaled.
      (bits & (SCALED | UNSCALED)) == SCALED
  end
  private_constant :ComponentFlags
end
