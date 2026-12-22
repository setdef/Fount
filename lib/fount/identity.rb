# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Identity < Data.define(:tables)
    # Name IDs 16 and 17 are a face's typographic family and subfamily,
    # and 1 and 2 its family and subfamily, which a face of a family of
    # more than four styles names differently.
    FAMILY = [16, 1].freeze

    STYLE = [17, 2].freeze

    def family = names.strings(*FAMILY).first.to_s

    def style = names.strings(*STYLE).first.to_s

    def families = names.strings(*FAMILY).uniq

    def family?(name) = families.any? { it.casecmp?(name) }

    def weight = os2_table&.weight || header.weight

    def width = os2_table&.width || OS2Table::NORMAL_WIDTH

    def italic? = Slant.new(tables).italic?

    private def names = NameTable.new(tables["name"])

    private def os2_table = tables.found("OS/2")&.then { OS2Table.new(it) }

    private def header = Header.new(tables["head"])
  end
  private_constant :Identity
end
