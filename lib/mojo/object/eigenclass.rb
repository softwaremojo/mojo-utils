# frozen_string_literal: true

module Mojo
  module Object
    module Eigenclass
      def eigenclass
        class << self
          self
        end
      end
    end
  end

  maybe_include Object::Eigenclass
end
