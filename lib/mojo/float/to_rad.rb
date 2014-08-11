# :nodoc:
module Mojo
  # :nodoc:
  module Float
    # :nodoc:
    module ToRad
      RADIAN_PER_DEGREE = Math::PI / 180.0

      def to_rad
        self * RADIAN_PER_DEGREE
      end

    end
  end
end

Float.class_exec  { include Mojo::Float::ToRad }
Fixnum.class_exec { include Mojo::Float::ToRad }
