# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PostTable < Data.define(:bytes)
    def slanted? = !bytes.uint32_at(4).zero?
  end
  private_constant :PostTable
end
