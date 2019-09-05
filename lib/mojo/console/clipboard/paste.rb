# frozen_string_literal: true

module Mojo
  module Console
    module Clipboard
      def paste
        IO.popen('pbpaste', 'r').read
      end
    end
  end
end
