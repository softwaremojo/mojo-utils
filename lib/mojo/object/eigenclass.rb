# :nodoc:
module Mojo
  # :nodoc:
  module Object
    # :nodoc:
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
