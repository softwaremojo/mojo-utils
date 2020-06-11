# frozen_string_literal: true

require 'mojo/include'
require 'mojo/console'
require 'mojo/console/prompt/pry'

Mojo::Console::Prompt.apply!

Pry.config.pager = false
Pry.config.color = true
Pry.config.editor = 'nvim'

Pry.config.commands.alias_command 'h', 'hist -T 20', desc: 'Last 20 commands'
Pry.config.commands.alias_command 'hg', 'hist -T 20 -G', desc: 'Last 20 commands matching expr'
Pry.config.commands.alias_command 'hG', 'hist -G', desc: 'Commands matching expression ever used'
Pry.config.commands.alias_command 'hr', 'hist -r', desc: 'hist -r <command number> to run a command'

Pry.config.commands.command 'copy', 'Copy input to clipboard' do |input|
  IO.popen('pbcopy', 'w') { |io| io.write(input || pry_instance.last_result) }
end

Pry.config.commands.command 'ep', 'Evaluate clipboard contents' do
  target.eval(IO.popen('pbpaste', 'r').read)
end

Pry.config.commands.command 'paste', 'Paste clipboard contents' do
  IO.popen('pbpaste', 'r').read
end

Pry.config.commands.command 'subl', 'Open gem in Sublime Text' do |input|
  `gem open #{input} --editor subl`
end

if defined?(PryByebug)
  def pry_debug
    Pry.commands.alias_command 'w', 'whereami'
    Pry.commands.alias_command 's', 'step'
    Pry.commands.alias_command 'n', 'next'
    Pry.commands.alias_command 'c', 'continue'
    Pry.commands.alias_command 'f', 'finish'
    Pry.commands.alias_command 'ff', 'frame'
    Pry.commands.alias_command 'u', 'up'
    Pry.commands.alias_command 'd', 'down'
    Pry.commands.alias_command 'b', 'break'
  end
end
