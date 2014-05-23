# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Misc

      def dev_require(g)
        require "#{ File.expand_path(ENV['DEV_PATH']) }/#{ g.split('/')[0] }/lib/#{ g }"
      end

    end
  end
end
