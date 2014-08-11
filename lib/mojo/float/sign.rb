# :nodoc:
module Mojo
  # :nodoc:
  module Float
    # :nodoc:
    module Sign

      def sign
        self <=> 0
      end

    end
  end
end

Float.class_exec  { include Mojo::Float::Sign }
Fixnum.class_exec { include Mojo::Float::Sign }
