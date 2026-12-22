# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  module FixedNumbers
    # A number's last 16 bits are its fraction.
    ONE = 65_536

    WHOLE = NumberForms::SHARED.transform_values { |form| -> (first, cursor) { form.call(first, cursor) * ONE } }

    FORMS = { **WHOLE, 255 => -> (_, cursor) { cursor.long } }.freeze
  end
  private_constant :FixedNumbers
end
