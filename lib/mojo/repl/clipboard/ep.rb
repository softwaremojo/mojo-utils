# frozen_string_literal: true

require 'mojo/repl/clipboard/paste'

module Mojo
  module REPL
    module Clipboard
      def ep
        ::IRB.CurrentContext.workspace.evaluate(self, paste)
      end
    end
  end
end
