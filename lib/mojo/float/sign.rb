# frozen_string_literal: true

module Mojo
  module Float
    module Sign
      def sign
        self <=> 0
      end
    end
  end
end

Float.class_exec { include Mojo::Float::Sign }
Integer.class_exec { include Mojo::Float::Sign }
