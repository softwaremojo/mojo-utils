# frozen_string_literal: true

lib = File.expand_path 'lib', __dir__
$LOAD_PATH.unshift lib unless $LOAD_PATH.include? lib
require 'mojo/version'

Gem::Specification.new do |s|
  s.name        = 'mojo-fission'
  s.version     = Mojo::VERSION
  s.date        = Time.new.strftime '%Y-%m-%d'
  s.author      = 'Fission Xuiptz'
  s.email       = 'fissionxuiptz@softwaremojo.com'
  s.homepage    = 'http://gitlab.com/fissionxuiptz/mojo'
  s.license     = 'MIT'

  s.summary     = 'SoftwareMojo library'
  s.description = 'A library of useful ruby stuff'

  s.files       = `git ls-files`.split "\n"
  s.extensions  = ['ext/damerau_levenshtein/extconf.rb']
  s.executables = s.files.grep(%r{^bin/}) { |f| File.basename f }
  s.test_files  = s.files.grep(%r{^(test|spec|features)/})
  s.require_paths = ['lib']

  s.add_runtime_dependency('rainbow', ['~> 3.0'])
end
