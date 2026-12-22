# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module NumberForms
    NEAR_ZERO = -> (first, _) { first - 139 }

    ABOVE_ZERO = -> (first, cursor) { (256 * (first - 247)) + cursor.byte + 108 }

    BELOW_ZERO = -> (first, cursor) { (256 * (251 - first)) - cursor.byte - 108 }

    SHORT = -> (_, cursor) { cursor.short }

    SHARED = { 28..28 => SHORT, 32..246 => NEAR_ZERO, 247..250 => ABOVE_ZERO, 251..254 => BELOW_ZERO }.flat_map { |bytes, form| bytes.map { [it, form] } }.to_h.freeze
  end
  private_constant :NumberForms
end
