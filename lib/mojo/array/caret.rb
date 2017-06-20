# frozen_string_literal: true

module Mojo
  module Array
    module Caret
      def ^(other)
        (self - other) | (other - self)
      end
    end
  end
end

Array.class_exec { include Mojo::Array::Caret }
