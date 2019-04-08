# frozen_string_literal: true

module Mojo
  module IRB
    module Shell
      def pwd
        Dir.pwd
      end
    end
  end
end
