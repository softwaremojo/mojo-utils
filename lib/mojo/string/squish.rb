# frozen_string_literal: true

module Mojo
  module String
    module Squish
      def squish
        dup.squish!
      end

      def squish!
        strip!
        gsub!(/[[:space:]]+/, ' ')
      end
    end
  end
end

String.include Mojo::String::Squish
