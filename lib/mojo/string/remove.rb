# :nodoc:
module Mojo
  # :nodoc:
  module String
    # :nodoc:
    module Remove

      def remove(pattern)
        dup.remove!(pattern)
      end

      def remove!(pattern)
        gsub!(pattern, '')
      end

    end
  end
end

String.class_exec { include Mojo::String::Remove }
