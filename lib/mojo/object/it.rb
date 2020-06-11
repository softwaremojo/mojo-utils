# frozen_string_literal: true

module Mojo
  module Object
    module It
      def it
        self
      end
    end
  end

  maybe_include Object::It
end
