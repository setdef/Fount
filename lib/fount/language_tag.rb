# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LanguageTag < Data.define(:record, :storage)
    SIZE = 4

    # A tag of English starts so: "en", alone or before a subtag, in the
    # table's UTF-16BE.
    ENGLISH = "en".encode(Encoding::UTF_16BE).b.freeze

    SUBTAGGED = "en-".encode(Encoding::UTF_16BE).b.freeze

    # In BCP 47, the case of a tag has no meaning.
    def english? = [ENGLISH, SUBTAGGED].include?(start.downcase)

    private def start = whole? ? storage.slice(offset, start_length) : ""

    private def whole? = offset + length <= storage.size

    # Only the start of a tag is read, since any number of names can share
    # one that is 65,535 bytes long.
    private def start_length = [length, SUBTAGGED.bytesize].min

    private def length = record.uint16_at(0)

    private def offset = record.uint16_at(2)
  end
  private_constant :LanguageTag
end
