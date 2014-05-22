require_relative 'remove'

# :nodoc:
module Mojo
  # :nodoc:
  module String
    # :nodoc:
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
