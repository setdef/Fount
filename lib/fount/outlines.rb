# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Outlines
    def self.of(tables) = tables.found("glyf") ? TrueTypeOutlines.new(tables) : UnreadOutlines.new
  end
  private_constant :Outlines
end
