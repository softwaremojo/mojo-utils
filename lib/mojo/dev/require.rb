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

      def dev_reload
        dev_load @@_last_loaded if defined? @@_last_loaded
      end

      def dev_retry
        dev_reload
        eval last_command
      end

      alias_method :drl, :dev_reload
      alias_method :drt, :dev_retry

      private

      def __req(g, _load = false)
        return puts '$DEV_PATH must be set' unless ENV['DEV_PATH']

        @@_last_loaded = g
        g.sub!(/\.rb$/, '')
        f = "#{ File.expand_path(ENV['DEV_PATH']) }/#{ g.split('/')[0] }/lib/#{ g }#{ '.rb' if _load }"

        _load ? load(f) : require(f)
      end

      def last_command
        last = Readline::HISTORY.to_a[-2]
        ['dev_retry', 'drt'].include?(last) ? @@_last_command : (@@_last_command = last)
      end

    end
  end
end

include Mojo::Dev::Require
