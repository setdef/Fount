# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Face < Data.define(:tables, :kerning)
    private_class_method :new, :[]
    private :tables, :kerning

    # A Font takes what only a face holds, so its constructor is private.
    def at(size) = Font.__send__(:new, Measures.new(metrics, size), compositor)

    def metrics = tables.metrics

    def family = identity.family

    def style = identity.style

    def families = identity.families

    def family?(name) = identity.family?(name)

    def weight = identity.weight

    def italic? = identity.italic?

    private def compositor = Compositor.new(tables, kerning)

    private def identity = Identity.new(tables)
  end
end
