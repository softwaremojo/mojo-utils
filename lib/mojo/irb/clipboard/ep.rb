require_relative 'paste'

# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Clipboard

      def ep
        ::IRB.CurrentContext.workspace.evaluate(self, paste)
      end

    end
  end
end
