# frozen_string_literal: true

module Mojo
  module Console
    module Clipboard
      def copy(data)
        IO.popen('pbcopy', 'w') { |io| io.write(data) }
      end
    end
  end
end
