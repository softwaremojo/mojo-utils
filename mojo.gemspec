# frozen_string_literal: true

# Gemfury doesn't like __dir__
lib = File.expand_path "../lib", __FILE__ # rubocop:disable Style/ExpandPathArguments
$LOAD_PATH.unshift lib unless $LOAD_PATH.include? lib
require "mojo/version"

Gem::Specification.new do |s|
  s.name        = "mojo-utils"
  s.version     = Mojo::VERSION
  s.author      = "Sauce"
  s.email       = "sauce@softwaremojo.com"
  s.homepage    = "github.com/softwaremojo/mojo-utils"
  s.license     = "MIT"

  s.summary     = "SoftwareMojo REPL utilities"
  s.description = "A library of useful ruby stuff"

  s.files         = `git ls-files`.split "\n"
  s.executables   = s.files.grep(%r{^bin/}) { |f| File.basename f }
  s.require_paths = ["lib"]

  s.required_ruby_version = Gem::Requirement.new(">= 3.4")

  s.add_dependency "activesupport", ">= 5", "<= 100"
  s.add_dependency "amazing_print", ">= 1.2", "<= 100"
  s.add_dependency "benchmark", ">= 0.5", "<= 100"
  s.add_dependency "hirber", ">= 0.8", "<= 100"
  s.add_dependency "rainbow", ">= 3.0", "<= 100"
  s.add_dependency "unicode-display_width", ">= 1.8", "<= 100"

  s.metadata["rubygems_mfa_required"] = "true"
end
