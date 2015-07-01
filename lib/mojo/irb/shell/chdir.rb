# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Shell

      def chdir(target = ENV['HOME'])
        Dir.chdir(target.strip)
        "Directory changed to #{ Dir.pwd }"
      end

    end
  end
end
