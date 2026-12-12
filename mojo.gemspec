# frozen_string_literal: true

require_relative 'lib/mojo/version'

Gem::Specification.new do |s|
  s.name        = 'mojo-utils'
  s.version     = Mojo::VERSION
  s.author      = 'Sauce'
  s.email       = 'sauce@softwaremojo.com'
  s.homepage    = 'https://github.com/softwaremojo/mojo-utils'
  s.license     = 'MIT'

  s.summary     = 'Ruby jiggery-pokery mojo'
  s.description = 'Helpful jiggery-pokery for Ruby REPLs'

  # Ship only what's needed to run it; the tests and tooling stay in the repo.
  s.files         = Dir['lib/**/*.rb', 'README.md', 'LICENSE']
  s.require_paths = ['lib']

  s.required_ruby_version = Gem::Requirement.new('>= 3.4')

  s.add_dependency 'activesupport', '>= 7'
  s.add_dependency 'amazing_print', '~> 3'
  s.add_dependency 'benchmark', '~> 0'
  s.add_dependency 'rainbow', '~> 3'
  s.add_dependency 'unicode-display_width', '~> 3'

  s.metadata['source_code_uri'] = s.homepage
  s.metadata['bug_tracker_uri'] = "#{s.homepage}/issues"
  s.metadata['rubygems_mfa_required'] = 'true'
end
