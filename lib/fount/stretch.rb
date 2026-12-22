# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Stretch < Data.define(:points, :to)
    def segment = controls.empty? ? line : curve

    private def line = Line.new(from, to)

    private def curve = Curve.new(from, controls, to)

    private def from = points.first

    private def controls = points.drop(1)
  end
  private_constant :Stretch
end
