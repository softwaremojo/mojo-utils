# frozen_string_literal: true

require 'mojo/console/prompt/ragnoster'

module Mojo
  module Console
    module Prompt
      module_function

      def pwd
        Dir.pwd.sub(ENV['HOME'], '~')
      end

      def size(str = prompt)
        str.gsub(/\e\[.*?m/, '').size
      end
    end
  end
end

%i[Pry IRB].each do |repl|
  next unless Object.const_defined? repl

  require "mojo/console/prompt/#{repl.to_s.underscore}"
  Mojo::Console::Prompt.apply!
end

require 'readline'

warn 'Warning: Using Editline instead of Readline' if Readline::VERSION =~ /editline/i

old_winch = trap 'WINCH' do
  Readline.set_screen_size $1.to_i, $2.to_i if `stty size` =~ /\A(\d+) (\d+)\n\z/
  old_winch.call if old_winch && old_winch != 'SYSTEM_DEFAULT'
end
