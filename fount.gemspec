# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "fount"
  spec.version = "0.4.1"
  spec.authors = ["setdef"]
  spec.summary = "Type measured from the typeface itself, in pure Ruby: a face's ascent, descent, cap height, and the width of a string, read from its font file"
  spec.homepage = "https://github.com/setdef/Fount"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSES/{AGPL-3.0-or-later,CC-BY-SA-4.0}.txt"]
  spec.metadata["rubygems_mfa_required"] = "true"
end
