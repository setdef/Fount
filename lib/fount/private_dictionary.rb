# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PrivateDictionary < Data.define(:font, :owner)
    # The operator that says, in the dictionary that has a private one, how
    # long that is, and where it is.
    PRIVATE = 18

    # The operator that says where the subroutines are, from the start of the
    # dictionary.
    SUBROUTINES = 19

    # The operator that says which of a variable font's lists of regions its
    # glyphs change in.
    VARIATION = 22

    def subroutines = entries.key?(SUBROUTINES) ? index(entries.offset(SUBROUTINES)) : ObjectIndex::EMPTY

    def variation = entries.key?(VARIATION) ? entries.offset(VARIATION) : 0

    private def index(offset) = font.index(start + offset)

    private def entries = CompactDictionary.read(code)

    private def code = font.bytes.slice(start, size)

    private def size = owner.offsets(PRIVATE, 2).fetch(0)

    private def start = owner.offset(PRIVATE)
  end
  private_constant :PrivateDictionary
end
