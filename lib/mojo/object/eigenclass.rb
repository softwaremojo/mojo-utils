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

Object.class_exec { include Mojo::Object::Eigenclass }
