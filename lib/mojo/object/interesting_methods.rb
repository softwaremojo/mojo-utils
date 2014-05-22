# :nodoc:
module Mojo
  # :nodoc:
  module Object
    # :nodoc:
    module InterestingMethods

      def interesting_methods(obj = self)
        (obj.methods - ::Object.new.methods).sort
      end

    end
  end
end

Object.class_exec { include Mojo::Object::InterestingMethods }
