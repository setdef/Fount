# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class TableDirectory < Data.define(:bytes)
    # The sfnt versions of TrueType outlines, of CFF outlines, and Apple's
    # two other names for TrueType outlines.
    VERSIONS = [0x00010000, 0x4F54544F, 0x74727565, 0x74797031].freeze

    def self.read(source, offset) = of(source, offset, face(source, offset).uint16_at(4))

    def self.face(source, offset) = source.read(offset, 12).tap { raise Malformed, "#{source.path} holds no font at byte #{offset}" unless VERSIONS.include?(it.uint32_at(0)) }

    def self.of(source, offset, count) = new(source.read(offset + 12, TableRecord::SIZE * count))

    def read(source, tag) = place(tag)&.then { TableRecord.at(bytes, it).read(source) }

    private def place(tag) = TableRecord.tags(bytes).rindex(tag)
  end
  private_constant :TableDirectory
end
