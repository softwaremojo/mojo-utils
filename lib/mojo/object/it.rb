# frozen_string_literal: true

module Mojo
  module Object
    module It
      def it
        self
      end
    end
  end
end

Object.include Mojo::Object::It
