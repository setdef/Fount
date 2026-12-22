# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module KernSubtables
    def and_following(count) = count.positive? ? [self, *following.and_following(count - 1)] : []
  end
  private_constant :KernSubtables
end
