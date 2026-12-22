# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbconfig"

module Fount
  class FontDirectories < Data.define(:platform, :home, :environment)
    MACOS = /darwin/

    WINDOWS = /mswin|mingw|cygwin/

    def self.standard = new(RbConfig::CONFIG["host_os"], Dir.home, ENV.to_h)

    def all = MACOS.match?(platform) ? macos : others

    private def others = WINDOWS.match?(platform) ? windows : unix

    private def macos = ["/System/Library/Fonts", "/Library/Fonts", File.join(home, "Library", "Fonts")]

    private def windows = WindowsFolders.new(home, environment).all

    private def unix = ["/usr/share/fonts", "/usr/local/share/fonts", File.join(data_home, "fonts"), File.join(home, ".fonts")]

    private def data_home = environment.fetch("XDG_DATA_HOME") { File.join(home, ".local", "share") }
  end
  private_constant :FontDirectories
end
