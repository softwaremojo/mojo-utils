# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Shell

      def cat(file = '')
        puts `cat #{ file }` unless file.empty?
      end

    end
  end
end
