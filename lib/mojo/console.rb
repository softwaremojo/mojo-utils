# frozen_string_literal: true

# Resolve CGI before Amazing Print autoloads it and Active Support loads its escapes.
require(RUBY_VERSION.start_with?('3.') ? 'cgi' : 'cgi/escape')
require 'amazing_print'
require 'mojo'

Dir["#{__dir__}/console/*.rb"].each do |file|
  require "mojo/console/#{File.basename(file, '.rb')}"
end

top_level.extend Hirb::Console               if defined? Hirb::Console
top_level.extend FactoryBot::Syntax::Methods if defined? FactoryBot::Syntax::Methods
