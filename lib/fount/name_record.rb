# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NameRecord < Data.define(:bytes, :tags)
    SIZE = 12

    def self.at(table, index, tags) = new(table.from(offset(index)), tags)

    def self.ids(table, count) = table.slice(offset(0), SIZE * count).unpack("x6nx4" * count)

    def self.offset(index) = 6 + (SIZE * index)

    def readable? = locale.readable?

    def rank = locale.rank

    def id = bytes.uint16_at(6)

    def length = bytes.uint16_at(8)

    def place = [locale.charset, bytes.uint32_at(8)]

    def string(storage) = locale.decode(raw(storage))

    private def raw(storage) = storage.slice(bytes.uint16_at(10), length)

    private def locale =
      # A record starts with its platform, its encoding, and its language.
      NameLocale.new(bytes, tags)
  end
  private_constant :NameRecord
end
