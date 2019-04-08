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

Float.include Mojo::Float::Sign
Integer.include Mojo::Float::Sign
