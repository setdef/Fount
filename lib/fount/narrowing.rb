# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module Narrowing
    def closest(listings) = listings.group_by { rank(it) }.min&.last || []
  end
  private_constant :Narrowing
end
