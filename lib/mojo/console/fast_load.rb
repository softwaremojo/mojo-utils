# frozen_string_literal: true

module Mojo
  module Console
    module FastLoad
      def fast_load(filename = nil)
        until filename
          if defined?(Hirb) && (files = list_rb_files).any?
            filename = choose(files)
          else
            puts 'No file specified'
            return
          end
        end

        filename << '.rb' unless filename.match?(/\.rb$/)
        Global.fast_loaded = filename
        load filename
      end

      def fast_reload
        fast_load Global.fast_loaded
      end

      def fast_retry
        fast_reload
        eval last_command
      end

      alias fl fast_load
      alias rl fast_reload
      alias rt fast_retry

      private

      def last_command
        %w[fast_retry rt].include?(cmd = Readline::HISTORY.to_a[-2]) ? Global.last_command : Global.last_command = cmd
      end

      def list_rb_files(dir = Dir.pwd)
        Dir.entries(dir).select { |f| f.match(/.*\.rb$/) }
      end

      def choose(files)
        menu(files, prompt: 'Choose a file (or ^C): ', directions: false).first
      end
    end
  end
end

TOPLEVEL_BINDING.eval('self').extend Mojo::Console::FastLoad
