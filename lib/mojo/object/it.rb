# :nodoc:
module Mojo
  # :nodoc:
  module Object
    # :nodoc:
    module It

      def it
        self
      end

    end
  end
end

Object.class_exec { include Mojo::Object::It }
