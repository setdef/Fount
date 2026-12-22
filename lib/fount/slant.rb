# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Slant < Data.define(:tables)
    def italic? =
      # Avenir Next's Bold Italic is marked italic only in its header, and
      # its Ultra Light Italic only by its italic angle.
      os2_table&.italic? || header.italic? || angled?

    private def angled? = tables.found("post")&.then { PostTable.new(it).slanted? } || false

    private def os2_table = tables.found("OS/2")&.then { OS2Table.new(it) }

    private def header = Header.new(tables["head"])
  end
  private_constant :Slant
end
