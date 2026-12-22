# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Identity
    def initialize(tables)
      @tables = tables
      @names = nil
    end

    def names = @names ||= FaceNames.new(NameTable.new(tables["name"]))

    def weight =
      # A weight class of 400 means regular, which a style name such as Bold
      # contradicts: macOS's Bangla MN Bold has that class. Any other class
      # stands, even where a style name has a word for another weight, as
      # Hoefler Text Black's 700 does.
      tabled_weight.then { (it == OS2Table::REGULAR_WEIGHT) ? style_words.weight || it : it }

    def width = os2_table&.width || OS2Table::NORMAL_WIDTH

    def italic? =
      # macOS's Helvetica Neue Medium Italic is upright by all its tables.
      Slant.new(tables).italic? || style_words.italic?

    private attr_reader :tables

    private def tabled_weight = os2_table&.weight || header.weight

    private def style_words =
      # A face without a naming table still has the weight and the slant of
      # its other tables.
      StyleWords.new(tables.found("name") ? names.styles : [])

    private def os2_table = tables.found("OS/2")&.then { OS2Table.new(it) }

    private def header = Header.new(tables["head"])
  end
  private_constant :Identity
end
