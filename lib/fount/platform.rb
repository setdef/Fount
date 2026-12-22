# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbconfig"

module Fount
  class Platform < Data.define(:host_os)
    MACOS = /darwin/

    WINDOWS = /mswin|mingw|cygwin/

    def self.standard = new(RbConfig::CONFIG["host_os"])

    def pick(macos:, windows:, others:) = MACOS.match?(host_os) ? macos : beyond_macos(windows, others)

    private def beyond_macos(windows, others) = WINDOWS.match?(host_os) ? windows : others
  end
  private_constant :Platform
end
