# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FlagRun < Data.define(:bytes, :wanted)
    # The bit of a flag that says how many more points have it is in the
    # next byte.
    REPEATED = 0x08

    def self.all(bytes, count) = Enumerator.produce(new(bytes, count)) { it.last? ? raise(StopIteration) : it.following }.to_a

    def last? = length >= wanted

    def flags = Array.new([length, wanted].min, flag)

    def size = repeated? ? 2 : 1

    def following = with(bytes: bytes.from(size), wanted: wanted - length)

    private def length = repeated? ? 1 + byte(1) : 1

    private def repeated? = flag.anybits?(REPEATED)

    private def flag = byte(0)

    private def byte(index) = bytes.slice(index, 1).ord
  end
  private_constant :FlagRun
end
