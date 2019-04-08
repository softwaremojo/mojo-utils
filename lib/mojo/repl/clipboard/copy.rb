# frozen_string_literal: true

module Mojo
  module REPL
    module Clipboard
      def copy(data)
        IO.popen('pbcopy', 'w') { |io| io.write(data) }
      end
    end
  end
end
