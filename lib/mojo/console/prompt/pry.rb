# frozen_string_literal: true

require 'mojo/console/config/pry'

module Mojo
  module Console
    module Prompt
      module_function

      def apply! # rubocop:disable Metrics/MethodLength
        input_method = Pry::VERSION > '0.12' ? :input_ring : :input_array

        prompts = [
          proc do |obj, level, pry|
            Ragnoster.new(
              line: pry.__send__(input_method).size,
              title: current_ruby,
              other: cwd,
              nesting: "#{Pry.view_clip(obj)}#{":#{level}" unless level.zero?}"
            ).build_prompt
          end,
          proc { Ragnoster.new(waiting: true).build_prompt }
        ]

        Pry.config.prompt =
          if Pry::VERSION > '0.12'
            Pry::Prompt.new('Mojo', 'Mojo Prompt', prompts)
          else
            prompts
          end
      end
    end
  end
end

AmazingPrint.pry!
