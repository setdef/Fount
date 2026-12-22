# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FontDirectoriesTest < Minitest::Test
  Directories = Fount.const_get(:FontDirectories)

  def platform(host_os) = Fount.const_get(:Platform).new(host_os)

  def test_macos_keeps_fonts_for_the_system_for_every_user_and_for_one_user = assert_equal ["/System/Library/Fonts", "/Library/Fonts", "/Users/ada/Library/Fonts"], Directories.new(platform("darwin25"), "/Users/ada", {}).all

  def test_linux_keeps_fonts_where_fontconfig_looks = assert_equal ["/usr/share/fonts", "/usr/local/share/fonts", "/home/ada/.local/share/fonts", "/home/ada/.fonts"], Directories.new(platform("linux-gnu"), "/home/ada", {}).all

  def test_linux_keeps_a_users_fonts_in_their_xdg_data_home = assert_equal "/data/ada/fonts", Directories.new(platform("linux-gnu"), "/home/ada", { "XDG_DATA_HOME" => "/data/ada" }).all[2]

  def test_windows_keeps_fonts_in_its_folder_and_each_users = assert_equal ["D:/OS/Fonts", "D:/Ada/Local/Microsoft/Windows/Fonts"], Directories.new(platform("mingw32"), "D:/Ada", { "WINDIR" => "D:/OS", "LOCALAPPDATA" => "D:/Ada/Local" }).all

  def test_windows_names_its_variables_in_any_case = assert_equal ["D:/OS/Fonts", "D:/Ada/Local/Microsoft/Windows/Fonts"], Directories.new(platform("mingw32"), "D:/Ada", { "windir" => "D:/OS", "LocalAppData" => "D:/Ada/Local" }).all

  def test_windows_keeps_its_folder_where_system_root_says_without_windir = assert_equal "D:/OS/Fonts", Directories.new(platform("mingw32"), "D:/Ada", { "SystemRoot" => "D:/OS" }).all.first

  def test_windows_keeps_its_folder_where_windir_says_before_system_root = assert_equal "D:/OS/Fonts", Directories.new(platform("mingw32"), "D:/Ada", { "SYSTEMROOT" => "E:/Other", "windir" => "D:/OS" }).all.first

  def test_windows_keeps_its_folder_in_its_usual_place_by_default = assert_equal ["C:/Windows/Fonts", "C:/Users/ada/AppData/Local/Microsoft/Windows/Fonts"], Directories.new(platform("mswin64_140"), "C:/Users/ada", {}).all

  def test_the_standard_directories_are_this_systems = assert_equal Directories.new(platform(RbConfig::CONFIG["host_os"]), Dir.home, ENV.to_h), Directories.standard
end
