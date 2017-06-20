# frozen_string_literal: true

module Mojo
  module Object
    module Display
      def display
        tap { |o| puts o }
      end
    end
  end
end

Object.class_exec { include Mojo::Object::Display }
