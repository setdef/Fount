# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class VariableCompactFont < Data.define(:bytes)
    VERSION = 2

    # How many bytes the count of an index takes up.
    COUNT_WIDTH = 4

    def dictionary = CompactDictionary.read(bytes.slice(header_size, dictionary_size))

    def subroutines = index(header_size + dictionary_size)

    def index(offset) = ObjectIndex.new(bytes.from(offset), COUNT_WIDTH)

    private def header_size = CompactHeader.new(bytes, VERSION).size

    private def dictionary_size = bytes.uint16_at(3)
  end
  private_constant :VariableCompactFont
end
