# frozen_string_literal: true

require 'mojo/console/prompt/builder'

module Mojo
  module Console
    # A Powerline-style prompt showing the Ruby, working directory, context,
    # time and input counter. Seeing the Ruby and directory on every line
    # matters when hopping between projects, each with its own Ruby.
    #
    # The separators and Ruby glyph come from Powerline and Nerd Fonts, so the
    # terminal needs a patched font to render them.
    module Prompt
      module_function

      # The working directory with $HOME shortened to ~, to keep the prompt
      # narrow.
      def pwd
        Dir.pwd.sub Dir.home, '~'
      end
    end
  end
end

# Configure only the first REPL found, checking IRB before Pry.
%i[IRB Pry].each do |repl|
  next unless Object.const_defined? repl

  require "mojo/console/prompt/#{repl.to_s.underscore}"
  Mojo::Console::Prompt.apply!
  break
end
