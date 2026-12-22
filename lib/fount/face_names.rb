# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceNames
    # Name IDs 16 and 17 are a face's typographic family and subfamily,
    # and 1 and 2 its family and subfamily, which a face of a family of
    # more than four styles names differently.
    FAMILY = [16, 1].freeze

    STYLE = [17, 2].freeze

    # The subfamilies, name ID 2, of the four styles that the OpenType
    # specification links into one family, in either of its words for them.
    BASIC_STYLES = ["regular", "italic", "oblique", "bold", "bold italic", "bold oblique"].freeze

    def initialize(table)
      @table = table
      @strings = {}
    end

    def family = families.first.to_s

    def style = styles.first.to_s

    def style_words = @style_words ||= StyleWords.of(styles)

    def listed = @listed ||= ListedNames.new(self)

    def styles = @styles ||= named(STYLE)

    def families = @families ||= named(FAMILY).uniq

    def family?(name) = families.any? { it.casecmp?(name) }

    def linked_families = strings(FAMILY).fetch(1, []).uniq

    def basic_style? = strings(STYLE).fetch(2, []).any? { BASIC_STYLES.include?(it.downcase) }

    private def named(ids) = ids.flat_map { strings(ids).fetch(it, []) }

    private def strings(ids) = @strings.fetch(ids) { @strings[ids] = @table.strings(*ids) }
  end
  private_constant :FaceNames
end
