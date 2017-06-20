# frozen_string_literal: true

require 'singleton'
require_relative '../global'

module Mojo
  module Dev
    module Require
      def dev_require(gem_name)
        __req gem_name
      end

      def dev_load(gem_name)
        __req gem_name, true
      end

      def dev_reload
        dev_load Global.last_loaded if Global.last_loaded
      end

      def dev_retry
        dev_reload
        eval last_command
      end

      alias drl dev_reload
      alias drt dev_retry

      private

      def __req(gem_name, use_load = false)
        return puts '$DEV_PATH must be set' unless ENV['DEV_PATH']

        Global.last_loaded = gem_name
        gem_name.sub!(/\.rb$/, '')
        file = "#{File.expand_path(ENV['DEV_PATH'])}/#{gem_name.split('/')[0]}/lib/#{gem_name}#{'.rb' if use_load}"

        use_load ? load(file) : require(file)
      end

      def last_command
        %w[dev_retry drt].include?(cmd = Readline::HISTORY.to_a[-2]) ? Global.dev_last_command : (Global.dev_last_command = cmd)
      end
    end
  end
end

include Mojo::Dev::Require
