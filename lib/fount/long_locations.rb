# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class LongLocations < Data.define(:bytes)
    include Locations

    def at(index) = bytes.uint32_at(4 * index)
  end
  private_constant :LongLocations
end
