# frozen_string_literal: true

module Mojo
  module Float
    module ToRad
      RADIAN_PER_DEGREE = Math::PI / 180.0

      def to_rad
        self * RADIAN_PER_DEGREE
      end
    end
  end
end

Float.include Mojo::Float::ToRad
Integer.include Mojo::Float::ToRad
