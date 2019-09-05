# frozen_string_literal: true

module Mojo
  module Console
    module Shell
      def cat(file = '')
        puts `cat #{ file }` unless file.empty?
      end
    end
  end
end
