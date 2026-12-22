# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CompositeGlyph < Data.define(:bytes)
    def contours(assembly) = components.each_with_object(Composition.new) { |component, composition| composition.add(component, assembly) }.contours

    private def components = Component.all(bytes.from(10))
  end
  private_constant :CompositeGlyph
end
