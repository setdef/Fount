# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module KernSubtables
    def and_following(count) = starts(count).map { with(bytes: it) }

    def rest = bytes.from(whole_length)

    private def starts(count) = Enumerator.produce(bytes) { after(it) }.take(possible(count))

    private def possible(count) =
      # On Windows, Enumerator#take raises RangeError for a count that isn't
      # below 2,147,483,648. A table has fewer subtables than bytes, so
      # stopping one past them still reads past the end of a table that says
      # it has more.
      [count, bytes.size + 1].min

    private def after(bytes) = with(bytes:).rest

    private def whole_length =
      # A subtable shorter than its header would be followed by itself, or by
      # a part of itself, and Apple's layout can count 4,294,967,295 of them.
      length.tap { raise Malformed, "a kerning subtable of #{it} bytes is shorter than its header" if it < header }
  end
  private_constant :KernSubtables
end
