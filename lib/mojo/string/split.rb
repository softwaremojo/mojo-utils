# :nodoc:
module Mojo
  # :nodoc:
  module String
    # :nodoc:
    module Split

      def /(str)
        split str
      end

    end
  end
end

String.class_exec { include Mojo::String::Split }
