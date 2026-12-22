# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class WindowsFolders < Data.define(:home, :environment)
    def all = [File.join(windows_folder, "Fonts"), File.join(local_data, "Microsoft", "Windows", "Fonts")]

    private def windows_folder = variables.values_at("WINDIR", "SYSTEMROOT").compact.fetch(0, "C:/Windows")

    private def local_data =
      # Windows keeps fonts installed for one user in their local
      # application data.
      variables.fetch("LOCALAPPDATA") { File.join(home, "AppData", "Local") }

    private def variables = environment.transform_keys(&:upcase)
  end
  private_constant :WindowsFolders
end
