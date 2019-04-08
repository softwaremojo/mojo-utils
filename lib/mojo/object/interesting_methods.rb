# frozen_string_literal: true

module Mojo
  module Object
    module InterestingMethods
      def interesting_methods(obj = self)
        (obj.methods - (obj.is_a? Class ? ::Object : ::Object.new).methods).sort
      end
    end
  end
end

Object.class_exec { include Mojo::Object::InterestingMethods }
