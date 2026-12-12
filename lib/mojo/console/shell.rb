# frozen_string_literal: true

module Mojo
  module Console
    # Bridges the clipboard into the session, for working with something
    # copied from a browser or a log without pasting it into a string literal.
    module Shell
      # The clipboard's text. Relies on macOS's +pbpaste+.
      def paste
        IO.popen('pbpaste', 'r').read
      end
    end
  end
end

top_level.extend Mojo::Console::Shell
