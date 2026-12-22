# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class NoStep < Data.define
    def size = 0

    def distance(_bytes, _start) = 0
  end
  private_constant :NoStep
end
