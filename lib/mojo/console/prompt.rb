# frozen_string_literal: true

require 'mojo/console/prompt/ragnoster'

module Mojo
  module Console
    module Prompt
      module_function

      def current_ruby
        [(RUBY_ENGINE == 'ruby' ? nil : RUBY_ENGINE), RUBY_VERSION].compact.join(' ')
      end

      def cwd
        Dir.pwd.sub(ENV['HOME'], '~')
      end

      def size(str = prompt)
        str.gsub(/\e\[.*?m/, '').size
      end
    end
  end
end

%i[Pry Ripl IRB].each do |repl|
  break require("mojo/console/prompt/#{repl.to_s.underscore}") if Object.const_defined? repl
end

Mojo::Console::Prompt.apply!

require 'readline'

warn 'Warning: Using Editline instead of Readline' if Readline::VERSION =~ /editline/i

old_winch = trap 'WINCH' do
  Readline.set_screen_size $1.to_i, $2.to_i if `stty size` =~ /\A(\d+) (\d+)\n\z/
  old_winch.call if old_winch && old_winch != 'SYSTEM_DEFAULT'
end
