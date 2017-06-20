# frozen_string_literal: true

module Mojo
  module Symbol
    module With
      def with(*args, &block)
        ->(caller, *rest) { caller.send(self, *rest, *args, &block) }
      end
    end
  end
end

Symbol.class_exec { include Mojo::Symbol::With }
