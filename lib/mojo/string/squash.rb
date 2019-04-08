# frozen_string_literal: true

require 'mojo/string/remove'

module Mojo
  module String
    module Squash
      def squash
        dup.squash!
      end

      def squash!
        remove!(/[[:space:]]+/)
      end
    end
  end
end

String.include Mojo::String::Squash
