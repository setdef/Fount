# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Face < Data.define(:tables, :kerning)
    private_class_method :new, :[]
    private :tables, :kerning

    # A Font takes what only a face holds, so its constructor is private.
    def at(size) = Font.__send__(:new, Measures.new(metrics, size), compositor, letterforms)

    def outline(character) = letterforms.outline(character, 1.0)

    def metrics = tables.metrics

    # The faces of a collection can share their names, so a caller gets
    # copies, which it may change.
    def family = names.family.dup

    def style = names.style.dup

    def families = names.families.map(&:dup)

    def family?(name) = names.family?(name)

    def weight = identity.weight

    def width = WidthOrder.keyword(identity.width)

    def italic? = identity.italic?

    private def compositor = Compositor.new(tables, kerning)

    private def letterforms = Letterforms.new(tables)

    private def identity = Identity.new(tables)

    private def names = identity.names
  end
end
