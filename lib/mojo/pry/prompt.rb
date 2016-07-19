# encoding: UTF-8

require_relative '../colour'

# :nodoc:
module Mojo
  # :nodoc:
  module Pry
    # :nodoc:
    module Prompt
      CHAR      = ?❯
      WRAP      = proc { |str| '['.intern.red + str.to_s.intern.red(1) + ']'.intern.red }
      PROMPT    = " #{ CHAR.intern.red }#{ CHAR.intern.red(1) }#{ CHAR.intern.white } "
      SH_PROMPT = " #{ CHAR.intern.red }   "

      def self.apply!
        setup
      end

      def self.setup
        ::Pry.config.prompt = [
          proc { |obj, level, pry| prompt obj, level },
          proc { |obj, level, pry| SH_PROMPT }
        ]
      end

      def self.prompt(obj, level)
        [
          WRAP[current_ruby],
          WRAP[cwd],
          WRAP[Time.now.strftime('%Y-%m-%d %H:%M:%S')],
          WRAP["#{ ::Pry.view_clip obj }:#{ level }"]
        ].join('-') + PROMPT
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
    end
  end
end
