# frozen_string_literal: true

require 'rainbow/refinement'

using Rainbow

module Mojo
  module Console
    # Pry conveniences that used to live in a personal ~/.pryrc: a print hook,
    # Rails logging for the length of a session, shell-ish commands, history
    # shortcuts and pry-byebug's single-letter aliases. Installed only when
    # Pry is loaded.
    #
    # Named PrySetup rather than Pry so that the bare +Pry+ in the prompt code,
    # which is looked up inside Mojo::Console, still finds Pry itself.
    module PrySetup
      module_function

      def install!
        install_print_hook
        install_rails_hooks if defined? ::Rails
        install_commands
        install_history_aliases
        install_byebug_aliases if defined? ::PryByebug
      end

      # Wraps whatever print hook is set when mojo/console loads, which is
      # Amazing Print's once the prompt has called +AmazingPrint.pry!+.
      def install_print_hook
        ::Pry.config.print = printer(::Pry.config.print)
      end

      # Shows Active Record values with +table+, skips the echo after a
      # +shout+, and prints HTML-safe strings as strings, marked as safe, so
      # a view helper's output doesn't read as an opaque buffer object.
      # Anything else goes to +fallback+.
      def printer(fallback)
        proc do |output, value, pry|
          if value.is_a? ::ActiveSupport::SafeBuffer
            output.puts "#{value.to_str.ai}#{' (HTML safe)' if value.html_safe?}"
          elsif value == Mojo::DevNull
            nil
          elsif (rows = tabular_rows(value))
            Mojo.top_level.table(rows)
          else
            fallback.call(output, value, pry)
          end
        end
      end

      # The rows to tabulate when +value+ is a record, a relation, a query
      # result or a non-empty array of records; otherwise nil.
      def tabular_rows(value)
        return unless defined? ::ActiveRecord::Base

        case value
        when ::ActiveRecord::Base then [value]
        when ::ActiveRecord::Relation, ::ActiveRecord::Result then value
        when Array then value if value.any? && value.all?(::ActiveRecord::Base)
        end
      end

      # Shows each line's SQL while a session is open and puts the original
      # loggers back when it closes.
      def install_rails_hooks
        ::Pry.hooks.add_hook(:before_session, :mojo_rails_logging) do
          Mojo.top_level.log_to_stdout
        end

        ::Pry.hooks.add_hook(:after_session, :mojo_rails_logging) do
          Mojo.top_level.original_logging
        end
      end

      def install_commands
        commands = ::Pry.commands

        commands.block_command 'pwd', 'Print the working directory' do
          puts Mojo::Console::Prompt.pwd
        end

        commands.block_command 'chdir', 'Change directory, home by default' do |path|
          Dir.chdir File.expand_path((path || Dir.home).strip)
        end

        commands.block_command 'dir', 'List a directory, folders in blue' do |path|
          path = path.to_s
          path = File.join(Dir.pwd, path) unless path.start_with?('/')

          puts(Dir.entries(path).sort.map do |entry|
            File.directory?(File.join(path, entry)) ? "#{entry.blue}/" : entry
          end)
        end

        # +copy+ and +ep+ rely on macOS's +pbcopy+ and +pbpaste+, like +paste+.
        commands.block_command 'copy', 'Copy input or the last result' do |input|
          IO.popen('pbcopy', 'w') { |io| io.write(input || pry_instance.last_result) }
        end

        commands.block_command 'ep', 'Evaluate the clipboard contents' do
          target.eval(IO.popen('pbpaste', 'r').read)
        end

        commands.block_command 'clear', 'Clear the screen' do
          system 'clear'
          puts "Rails environment: #{::Rails.env}" if defined? ::Rails
        end
      end

      def install_history_aliases
        commands = ::Pry.commands

        commands.alias_command 'h', 'hist -T 20', desc: 'Last 20 commands'
        commands.alias_command 'hg', 'hist -T 20 -G',
          desc: 'Last 20 commands matching an expression'
        commands.alias_command 'hG', 'hist -G',
          desc: 'Every command ever used matching an expression'
        commands.alias_command 'hr', 'hist -r',
          desc: 'Run a command again by its number: hr <number>'
      end

      # +w+, +s+, +n+, +c+, +f+, +u+, +d+ and +b+, plus +fr+ for +frame+.
      def install_byebug_aliases
        %w[whereami step next continue finish up down break].each do |command|
          ::Pry.commands.alias_command command[0], command
        end

        ::Pry.commands.alias_command 'fr', 'frame'
      end
    end
  end
end

Mojo::Console::PrySetup.install! if defined? Pry
