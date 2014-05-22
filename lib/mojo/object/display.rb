# :nodoc:
module Mojo
  # :nodoc:
  module Object
    # :nodoc:
    module Display

      def display
        tap { |o| puts o }
      end

    end
  end
end

Object.class_exec { include Mojo::Object::Display }
