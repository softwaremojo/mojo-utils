# frozen_string_literal: true

require_relative 'remove'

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

String.class_exec { include Mojo::String::Squash }
