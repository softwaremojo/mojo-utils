# frozen_string_literal: true

module Mojo
  module Symbol
    module With
      def with(*args, &block)
        ->(caller, *rest) { caller.__send__(self, *rest, *args, &block) }
      end
    end
  end
end

Symbol.include Mojo::Symbol::With
