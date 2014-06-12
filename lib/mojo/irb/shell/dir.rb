# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Shell

      def dir
        puts Dir.entries(Dir.pwd).sort.map { |f| File.directory?(f) ? f.intern.blue << '/' : f }
      end

    end
  end
end
