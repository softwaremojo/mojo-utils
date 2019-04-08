# frozen_string_literal: true

module Mojo
  module Object
    module Eigenclass
      def eigenclass
        class << self
          self
        end
      end
    end
  end
end

Object.include Mojo::Object::Eigenclass
