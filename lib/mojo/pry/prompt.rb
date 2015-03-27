# encoding: UTF-8

require_relative '../colour'

# :nodoc:
module Mojo
  # :nodoc:
  module Pry
    # :nodoc:
    module Prompt
      CHAR      = ?❯
      WRAP      = proc { |str| '['.intern.red + str.intern.red(1) + ']'.intern.red }
      PROMPT    = " #{ CHAR.intern.red }#{ CHAR.intern.red(1) }#{ CHAR.intern.white } "
      SH_PROMPT = " #{ CHAR.intern.red }   "

      def self.apply!
        setup
      end

      private

      def colour(name, text)
        "\001#{Pry::Helpers::Text.send name, '{text}'}\002".sub '{text}', "\002#{text}\001"
      end

      def self.setup
        Pry.config.prompt = [
          proc do |object, nest_level, pry|
            prompt  = colour :bright_black, Pry.view_clip(object)
            prompt += ":#{nest_level}" if nest_level > 0
            prompt += colour :cyan, ' » '
          end, proc { |object, nest_level, pry| colour :cyan, '» ' }
        ]

        # ::IRB.conf[:PROMPT][:SHORT] = {
        #   PROMPT_I: "%03n:%i #{ CHAR * 3 } ",
        #   PROMPT_C: "%03n:%i   * ",
        #   PROMPT_S: "%03n:%i%l ",
        #   PROMPT_N: "%03n:%i #{ CHAR * 3 } ",
        #   RETURN:   "#{ CHAR * 3 } %s\n"
        # }

        # ::IRB.conf[:PROMPT][:INFORMATIVE] = {
        #   PROMPT_I: prompt,
        #   PROMPT_S: short_prompt << '%l',
        #   PROMPT_C: short_prompt,
        #   PROMPT_N: short_prompt,
        #   RETURN:   "#{ (CHAR * 3).intern.red } %s\n"
        # }

        # ::IRB.conf[:USE_READLINE] = true
        # ::IRB.conf[:AUTO_INDENT]  = false
        # ::IRB.conf[:HISTORY_FILE] = "#{ ENV['HOME'] }/.irb-save-history"
        # ::IRB.conf[:SAVE_HISTORY] = 1000
      end

      def self.prompt
        buf = []
        buf << WRAP[current_ruby]
        buf << WRAP[cwd]
        buf << WRAP[ni]
        buf.join('-') + PROMPT
      end

      def self.short_prompt
        ' ' * (size - size(WRAP[ni] + SH_PROMPT)) + WRAP[ni] + SH_PROMPT
      end

      def self.size(str = self.prompt)
        str.gsub(/\e\[.*?m/, '').size
      end

      def self.current_ruby
        @@current_ruby ||= ENV['RBENV_VERSION'] || `rbenv version-name`.strip
      end

      def self.cwd
        case Dir.pwd
        when '/'         then '/'
        when ENV['HOME'] then '~'
        else Dir.pwd.split('/').last
        end
      end

      def self.ni
        '%03n:%i'
      end
    end
  end
end
