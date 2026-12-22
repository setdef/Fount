# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Identity < Data.define(:tables)
    def names = FaceNames.new(NameTable.new(tables["name"]))

    def weight = os2_table&.weight || header.weight

    def width = os2_table&.width || OS2Table::NORMAL_WIDTH

    def italic? = Slant.new(tables).italic?

    private def os2_table = tables.found("OS/2")&.then { OS2Table.new(it) }

    private def header = Header.new(tables["head"])
  end
  private_constant :Identity
end
