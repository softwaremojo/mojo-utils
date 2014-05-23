# :nodoc:
module Mojo
  # :nodoc:
  module Array
    # :nodoc:
    module Caret

      def ^(other)
        (self - other) | (other - self)
      end

    end
  end
end

Array.class_exec { include Mojo::Array::Caret }
