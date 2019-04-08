# frozen_string_literal: true

module Mojo
  module REPL
    module Shell
      def pwd
        Dir.pwd
      end
    end
  end
end
