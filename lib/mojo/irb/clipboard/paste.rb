# frozen_string_literal: true

module Mojo
  module IRB
    module Clipboard
      def paste
        IO.popen('pbpaste', 'r').read
      end
    end
  end
end
