# frozen_string_literal: true

require 'rainbow/refinement'

using Rainbow

module Mojo
  module Console
    module Prompt
      module_function

      def apply! # rubocop:disable Metrics/MethodLength
        IRB.conf.merge!(
          USE_READLINE: true,
          AUTO_INDENT: false,
          HISTORY_FILE: "#{ENV['HOME']}/.irb-save-history}",
          SAVE_HISTORY: 1000,
          PROMPT_MODE: :INFORMATIVE,
          PROMPT: {
            SHORT: {
              PROMPT_I: "%n #{Ragnoster::SEPARATOR * 3} ",
              PROMPT_S: '%n%l ',
              PROMPT_C: '%n   * ',
              PROMPT_N: "%n #{Ragnoster::SEPARATOR * 3} ",
              RETURN: "#{Ragnoster::SEPARATOR.red} %s\n"
            },
            INFORMATIVE: {
              PROMPT_I: prompt,
              PROMPT_S: short_prompt,
              PROMPT_C: short_prompt,
              PROMPT_N: short_prompt,
              RETURN: "#{Ragnoster::SEPARATOR.red} %s\n"
            }
          }
        )
      end

      def prompt
        Ragnoster.new(
          line: '%n',
          title: current_ruby,
          other: cwd,
          nesting: '%m:%i'
        ).build_prompt
      end

      def short_prompt
        Ragnoster.new(waiting: true).build_prompt
      end

      def options
        {
          line: '%n',
          title: current_ruby,
          other: cwd,
          nesting: '%m:%i'
        }
      end
    end
  end
end

AmazingPrint.irb!
