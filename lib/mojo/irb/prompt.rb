# frozen_string_literal: true

require_relative '../colour'

module Mojo
  module IRB
    module Prompt
      CHAR      = '❯'
      WRAP      = proc { |str| '['.intern.red + str.intern.red(1) + ']'.intern.red }
      PROMPT    = " #{CHAR.intern.red}#{CHAR.intern.red(1)}#{CHAR.intern.white} "
      SH_PROMPT = " #{CHAR.intern.red}   "

      class << self
        def apply!
          setup
          ::IRB.conf[:PROMPT_MODE] = :INFORMATIVE
        end

        private

        def setup
          ::IRB.conf[:PROMPT][:SHORT] = {
            PROMPT_I: "%03n:%i #{CHAR * 3} ",
            PROMPT_C: '%03n:%i   * ',
            PROMPT_S: '%03n:%i%l ',
            PROMPT_N: "%03n:%i #{CHAR * 3} ",
            RETURN:   "#{CHAR * 3} %s\n"
          }

          ::IRB.conf[:PROMPT][:INFORMATIVE] = {
            PROMPT_I: prompt,
            PROMPT_S: short_prompt << '%l',
            PROMPT_C: short_prompt,
            PROMPT_N: short_prompt,
            RETURN:   "#{(CHAR * 3).intern.red} %s\n"
          }

          ::IRB.conf[:USE_READLINE] = true
          ::IRB.conf[:AUTO_INDENT]  = false
          ::IRB.conf[:HISTORY_FILE] = "#{ENV['HOME']}/.irb-save-history"
          ::IRB.conf[:SAVE_HISTORY] = 1000
        end

        def prompt
          buf = []
          buf << WRAP[current_ruby]
          buf << WRAP[cwd]
          buf << WRAP[ni]
          buf.join('-') + PROMPT
        end

        def short_prompt
          ' ' * (size - size(WRAP[ni] + SH_PROMPT)) + WRAP[ni] + SH_PROMPT
        end

        def size(str = prompt)
          str.gsub(/\e\[.*?m/, '').size
        end

        def current_ruby
          Global.current_ruby ||= ENV['RBENV_VERSION'] || `rbenv version-name`.strip
        end

        def cwd
          case Dir.pwd
          when '/'         then '/'
          when ENV['HOME'] then '~'
          else Dir.pwd.split('/').last
          end
        end

        def ni
          '%03n:%i'
        end
      end
    end
  end
end
