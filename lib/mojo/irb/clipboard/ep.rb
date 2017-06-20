# frozen_string_literal: true

require_relative 'paste'

module Mojo
  module IRB
    module Clipboard
      def ep
        ::IRB.CurrentContext.workspace.evaluate(self, paste)
      end
    end
  end
end
