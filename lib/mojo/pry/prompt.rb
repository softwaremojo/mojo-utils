# frozen_string_literal: true

require_relative '../colour'

module Mojo
  module Pry
    module Prompt
      CHAR      = '❯'
      WRAP      = proc { |str| '['.to_sym.red + str.to_s.to_sym.red(1) + ']'.to_sym.red }
      PROMPT    = " #{CHAR.to_sym.red}#{CHAR.to_sym.red(1)}#{CHAR.to_sym.white} "
      SH_PROMPT = " #{CHAR.to_sym.red}   "

      def self.apply!
        setup
      end

      def self.setup
        ::Pry.config.prompt = [
          proc { |obj, level, _pry| prompt obj, level },
          proc { |_obj, _level, _pry| SH_PROMPT }
        ]
      end

      def self.prompt(obj, level)
        [
          WRAP[current_ruby],
          WRAP[cwd],
          WRAP[Time.now.strftime('%Y-%m-%d %H:%M:%S')],
          WRAP["#{::Pry.view_clip obj}:#{level}"]
        ].join('-') + PROMPT
      end

      def self.current_ruby
        Global.current_ruby ||= ENV['RBENV_VERSION'] || `rbenv version-name`.strip
      end

      def self.cwd
        case Dir.pwd
        when '/'         then '/'
        when ENV['HOME'] then '~'
        else Dir.pwd.split('/').last
        end
      end
    end
  end
end
