# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Outlines
    def self.of(tables) = tables.found("glyf") ? TrueTypeOutlines.new(tables) : compact(tables)

    def self.compact(tables) = tables.found("CFF ")&.then { CompactOutlines.new(CompactGlyphs.of(CompactFont.new(it))) } || UnreadOutlines.new

    private_class_method :compact
  end
  private_constant :Outlines
end
