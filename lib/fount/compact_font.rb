# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompactFont < Data.define(:bytes)
    VERSION = 1

    # How many bytes the count of an index takes up.
    COUNT_WIDTH = 2

    def dictionary = CompactDictionary.read(dictionaries[0])

    def subroutines =
      # An index of strings is between the dictionaries and the subroutines.
      dictionaries.following.following

    def index(offset) = ObjectIndex.new(bytes.from(offset), COUNT_WIDTH)

    private def dictionaries =
      # An index of names is between the header and the dictionaries.
      index(CompactHeader.new(bytes, VERSION).size).following
  end
  private_constant :CompactFont
end
