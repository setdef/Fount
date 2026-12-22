# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactFont < Data.define(:bytes)
    VERSION = 1

    # How many bytes the count of an index takes up.
    COUNT_WIDTH = 2

    def fill_rule = :even_odd

    def dictionary = CompactDictionary.read(dictionaries[0])

    def subroutines =
      # An index of strings is between the dictionaries and the subroutines.
      dictionaries.following.following

    def index(offset) = ObjectIndex.new(bytes.from(offset), COUNT_WIDTH)

    private def dictionaries =
      # The header, whose third byte is its size, is followed by an index of
      # names.
      index(header[2]).following

    private def header = UnsignedNumbers.new(bytes, 1).tap { raise Malformed, "the CFF table isn't of version 1" unless it[0] == VERSION }
  end
  private_constant :CompactFont
end
