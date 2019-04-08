# frozen_string_literal: true

module Mojo
  module REPL
    module Shell
      def cat(file = '')
        puts `cat #{ file }` unless file.empty?
      end
    end
  end
end
