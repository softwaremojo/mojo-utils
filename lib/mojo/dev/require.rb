# :nodoc:
module Mojo
  # :nodoc:
  module Dev
    # :nodoc:
    module Require

      def dev_require(g)
        __req g
      end

      def dev_load(g)
        __req g, true
      end

      private

      def __req(g, _load = false)
        return puts '$DEV_PATH must be set' unless ENV['DEV_PATH']

        g.sub!(/\.rb$/, '')
        f = "#{ File.expand_path(ENV['DEV_PATH']) }/#{ g.split('/')[0] }/lib/#{ g }#{ '.rb' if _load }"

        _load ? load(f) : require(f)
      end

    end
  end
end

include Mojo::Dev::Require
