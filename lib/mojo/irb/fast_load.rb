# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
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

        filename << '.rb' unless filename =~ /\.rb$/
        @@recent = filename
        load filename
      end

      def fast_reload
        fast_load @@recent
      end

      def fast_retry
        fast_reload
        eval last_command
      end

      alias_method :fl, :fast_load
      alias_method :rl, :fast_reload
      alias_method :rt, :fast_retry

      private

      def last_command
        last = Readline::HISTORY.to_a[-2]
        ['fast_retry', 'rt'].include?(last) ? @@last : (@@last = last)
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

include Mojo::IRB::FastLoad
