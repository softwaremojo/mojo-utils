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

Array.include Mojo::Array::Caret
