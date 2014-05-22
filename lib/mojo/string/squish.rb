# :nodoc:
module Mojo
  # :nodoc:
  module String
    # :nodoc:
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

String.class_exec { include Mojo::String::Squish }
