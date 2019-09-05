# frozen_string_literal: true

require 'mojo/console/clipboard/paste'

module Mojo
  module Console
    module Clipboard
      def ep
        ::IRB.CurrentContext.workspace.evaluate(self, paste)
      end
    end
  end
end
