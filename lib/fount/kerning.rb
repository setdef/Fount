# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Kerning
    attr_reader :tables

    def initialize(tables)
      @tables = tables
      @scripts = {}
    end

    def for(script) =
      # Each script's kerning is found once, and keeps the pairs it has
      # read, so that a face reads its font file's kerning once however
      # many widths it measures, at any size.
      @scripts.fetch(script) { @scripts[script] = choose(script) }

    private def choose(script) =
      # Core Text and Chrome kern from the glyph positioning table when it
      # has kerning for the script, and from the kerning table otherwise.
      [positioning&.kerning(script), kern_table].compact.first

    private def positioning = tables.found("GPOS")&.then { GlyphPositioning.new(it) }

    private def kern_table = @kern_table ||= tables.found("kern")&.then { KernTable.of(it) } || KernTable.new([])
  end
  private_constant :Kerning
end
