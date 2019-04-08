# frozen_string_literal: true

module Mojo
  module IRB
    module Shell
      def cat(file = '')
        puts `cat #{ file }` unless file.empty?
      end
    end
  end
end
