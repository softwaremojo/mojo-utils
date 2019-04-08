# frozen_string_literal: true

module Mojo
  module String
    module Split
      def /(other)
        split other
      end
    end
  end
end

String.include Mojo::String::Split
