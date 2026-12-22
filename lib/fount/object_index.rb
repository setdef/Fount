# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ObjectIndex < Data.define(:bytes, :count_width)
    def [](number) = holds?(number) ? objects[number] : raise(Malformed, "an index has no object #{number}")

    def count = UnsignedNumbers.new(bytes, count_width)[0]

    def following = with(bytes: body.from(objects.finish))

    private def holds?(number) = (0...count).cover?(number)

    private def objects = IndexedObjects.new(body, count)

    private def body = bytes.from(count_width)

    # An index without objects: a count of 0.
    EMPTY = new(Bytes.of("\0\0"), 2)
  end
  private_constant :ObjectIndex
end
