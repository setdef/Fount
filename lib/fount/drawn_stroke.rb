# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class DrawnStroke < Data.define(:places)
    def points = [*controls, *finish]

    private def controls = places[...-1].to_a.map(&:off_curve)

    private def finish = places.last(1).map(&:on_curve)
  end
  private_constant :DrawnStroke
end
