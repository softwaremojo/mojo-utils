# frozen_string_literal: true

# Requiring this file changes the session: it extends the REPL's main object
# with every helper under mojo/console, installs the prompt and turns on
# Amazing Print. It's meant for ~/.irbrc or ~/.pryrc, not application code.

# Resolve CGI before Amazing Print autoloads it and Active Support loads its escapes.
require(RUBY_VERSION.start_with?('3.') ? 'cgi' : 'cgi/escape')
require 'amazing_print'
require 'mojo'

Dir["#{__dir__}/console/*.rb"].each do |file|
  require "mojo/console/#{File.basename(file, '.rb')}"
end

top_level.extend FactoryBot::Syntax::Methods if defined? FactoryBot::Syntax::Methods
