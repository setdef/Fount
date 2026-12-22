# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TableRecord < Data.define(:bytes)
    SIZE = 16

    def self.at(directory, index) = new(directory.from(SIZE * index))

    def self.tags(directory) = directory.size.then { |size| directory.slice(0, size).unpack("a4x12" * (size / SIZE)) }

    def read(source) = source.read(bytes.uint32_at(8), bytes.uint32_at(12))
  end
  private_constant :TableRecord
end
