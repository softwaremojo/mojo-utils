# frozen_string_literal: true

module Mojo
  module String
    module Remove
      def remove(pattern)
        dup.remove!(pattern)
      end

      def remove!(pattern)
        gsub!(pattern, '')
      end
    end
  end
end

String.class_exec { include Mojo::String::Remove }
