# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Bytes < Data.define(:data, :start)
    def self.of(data) = new(data.b.freeze, 0)

    def uint16_at(offset) = read("n", offset, 2)

    def int16_at(offset) = read("s>", offset, 2)

    def uint32_at(offset) = read("N", offset, 4)

    def uint16s_at(offset, count) = Array.new(count) { uint16_at(offset + (2 * it)) }

    def table(offset) = from(uint16_at(offset))

    def slice(offset, length) = data.byteslice(within(offset, offset + length), length).to_s

    def tag(offset) = read("a4", offset, 4)

    def from(offset) =
      # Not Data#with, which takes several times as long, and a part is made
      # for every record the gem reads.
      Bytes.new(data, start + offset)

    def size = data.bytesize - start

    private def read(format, offset, width) = data.unpack1(format, offset: within(offset, offset + width))

    private def within(offset, finish) = (finish <= size) ? start + offset : short(finish)

    private def short(finish) = raise(Malformed, "the font's data ends before byte #{start + finish}")
  end
  private_constant :Bytes
end
