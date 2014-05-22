# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Clipboard

      def paste
        IO.popen('pbpaste', 'r').read
      end

    end
  end
end
