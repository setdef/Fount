# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Contour < Data.define(:points, :segments)
    def initialize(points:, segments:)
      points = points.dup.freeze
      segments = segments.dup.freeze
      super
    end
  end
end
