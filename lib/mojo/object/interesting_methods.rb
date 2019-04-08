# frozen_string_literal: true

module Mojo
  module Object
    module InterestingMethods
      def interesting_methods(obj = self)
        (obj.methods - ::Object.methods - ::Object.new.methods).sort
      end
    end
  end
end

Object.class_exec { include Mojo::Object::InterestingMethods }
