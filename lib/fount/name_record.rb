# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameRecord < Data.define(:bytes)
    SIZE = 12

    def self.at(table, index) = new(table.from(offset(index)))

    def self.id_at(table, index) = table.uint16_at(offset(index) + 6)

    def self.offset(index) = 6 + (SIZE * index)

    private_class_method :offset

    def readable? = locale.readable?

    def rank(ids) =
      # Strings of the first ID come before those of the others, and a
      # string of an ID not among them after them all.
      [ids.index(id) || ids.size, locale.rank]

    def string(storage) = locale.decode(raw(storage))

    private def raw(storage) = storage.slice(bytes.uint16_at(10), bytes.uint16_at(8))

    private def locale =
      # A record starts with its platform, its encoding, and its language.
      NameLocale.new(bytes)

    private def id = bytes.uint16_at(6)
  end
  private_constant :NameRecord
end
