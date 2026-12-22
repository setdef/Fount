# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Outline < Data.define(:contours, :fill_rule)
    def initialize(contours:, fill_rule:)
      contours = contours.dup.freeze
      super
    end

    def empty? = contours.empty?
  end
end
