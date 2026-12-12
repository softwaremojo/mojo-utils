# frozen_string_literal: true

module Mojo
  module Console
    # The Pry flavour of the prompt. Pry calls its prompt procs for every line
    # with the current context and nesting, so this prompt can show live state
    # that IRB's format strings can't.
    module Prompt
      module_function

      def apply!
        version = "#{ruby_version} (mojo #{Mojo.version})"

        # The main prompt, then the continuation prompt for multi-line input.
        # The continuation's indent tracks the input counter's width so the
        # asterisk stays aligned once the counter reaches two digits.
        prompts = [
          proc do |*args|
            Builder.string(*args, version: version, pwd: pwd) do
              segment version,  :white,  :red
              segment pwd,      :yellow, :black
              pry_context       :white,  :red
              time              :yellow, :black
              pry_input_counter :white,  :red
            end
          end,
          proc do |*args|
            Builder.string(*args, version: version, pwd: pwd) do
              segment version
              segment pwd
              pry_context
              time

              indent = ' ' * (pry_input_count.to_s.size + 3)
              segment "#{indent}*", :white, :blue
            end
          end
        ]

        # Newer Pry expects a Pry::Prompt; older Pry took the array of procs.
        Pry.config.prompt =
          if defined? Pry::Prompt
            Pry::Prompt.new('mojo', 'mojo prompt', prompts)
          else
            prompts
          end
      end
    end
  end
end

AmazingPrint.pry!
