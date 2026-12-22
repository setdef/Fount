# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ShortLocations < Data.define(:bytes)
    include Locations

    def at(index) =
      # The short form of 'loca' holds each offset halved.
      2 * bytes.uint16_at(2 * index)
  end
  private_constant :ShortLocations
end
