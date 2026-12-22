# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Outlines
    # What reads the outlines in each table that may hold them, the one
    # preferred first. Every outline is filled by the nonzero rule, CFF ones
    # too, though the OpenType specification's page on CFF2 gives CFF the
    # even-odd rule: by that rule, a glyph whose contours overlap has holes
    # where they do. FreeType fills CFF outlines by the nonzero rule.
    SOURCES = {
      "glyf" => -> (tables) { TrueTypeOutlines.new(tables) },
      "CFF2" => -> (tables) { CompactOutlines.new(CompactGlyphs.of(VariableCompactFont.new(tables["CFF2"]), Blending)) },
      "CFF " => -> (tables) { CompactOutlines.new(CompactGlyphs.of(CompactFont.new(tables["CFF "]), Calculators)) },
    }.freeze

    def self.of(tables) = source(tables).call(tables)

    def self.source(tables) = SOURCES.fetch(tag(tables)) { -> (_) { UnreadOutlines.new } }

    def self.tag(tables) = SOURCES.keys.find { tables.found(it) }.to_s

    private_class_method :source, :tag
  end
  private_constant :Outlines
end
