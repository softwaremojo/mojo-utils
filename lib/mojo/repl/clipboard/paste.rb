# frozen_string_literal: true

module Mojo
  module REPL
    module Clipboard
      def paste
        IO.popen('pbpaste', 'r').read
      end
    end
  end
end
