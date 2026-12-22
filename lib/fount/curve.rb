# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Curve < Data.define(:from, :controls, :to)
    def initialize(from:, controls:, to:)
      controls = controls.dup.freeze
      super
    end
  end
end
