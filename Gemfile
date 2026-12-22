# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

source "https://rubygems.org"

gemspec

gem "rake", "~> 13.0"

# The gems that only the checks use.
group :check do
  gem "minitest", "~> 6.0"
  gem "simplecov", "~> 1.3"

  gem "rubocop", "~> 1.93"
  gem "rubycritic", "~> 5.0"
  # RubyCritic loads virtus, which requires ostruct without listing it, and
  # Ruby 4 has ostruct as a bundled gem, which a bundle holds only when listed.
  gem "ostruct", "~> 0.6.3"
  # Flog's scores move between releases, and the gate's limit is a score.
  gem "flog", "4.10.0"
  gem "flay", "~> 2.14"
  gem "reek", "~> 6.5"
  gem "steep", "~> 2.2"
  gem "rdoc", "~> 8.1"
end
