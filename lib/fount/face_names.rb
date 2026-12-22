# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FaceNames < Data.define(:table)
    # Name IDs 16 and 17 are a face's typographic family and subfamily,
    # and 1 and 2 its family and subfamily, which a face of a family of
    # more than four styles names differently.
    FAMILY = [16, 1].freeze

    STYLE = [17, 2].freeze

    def family = table.strings(*FAMILY).first.to_s

    def style = table.strings(*STYLE).first.to_s

    def families = table.strings(*FAMILY).uniq

    def family?(name) = families.any? { it.casecmp?(name) }
  end
  private_constant :FaceNames
end
