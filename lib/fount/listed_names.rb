# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ListedNames
    attr_reader :families, :linked_families, :basic_style

    def initialize(names)
      @families = names.families
      @linked_families = names.linked_families
      @basic_style = names.basic_style?
    end

    def family?(name) = families.any? { it.casecmp?(name) }

    def rank(name) =
      # Faces alike in width, style, and weight differ in what CSS has no
      # property for, so their names choose. A variant, such as Hoefler Text
      # Ornaments, is in a family of its own by name ID 1, or has a style of
      # its own by name ID 2.
      [linked_family?(name) ? 0 : 1, basic_style ? 0 : 1]

    private def linked_family?(name) = linked_families.any? { it.casecmp?(name) }
  end
  private_constant :ListedNames
end
