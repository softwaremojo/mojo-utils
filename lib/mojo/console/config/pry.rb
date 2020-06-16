# frozen_string_literal: true

Pry.config.print = proc do |output, value, pry|
  if defined?(ActiveSupport::SafeBuffer) && value.is_a?(ActiveSupport::SafeBuffer)
    output.print value.to_str.ai
    output.print ' (HTML safe)' if value.html_safe?
    output.puts
  else
    Hirb::View.view_or_page_output(value) || print.call(output, value, pry)
  end
end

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

if defined? PryByebug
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

org_logger_active_record = nil
org_logger_rails = nil

Pry.hooks.add_hook :before_session, :rails do
  require 'logger'

  new_logger = Logger.new(STDOUT)
  new_logger = ActiveSupport::TaggedLogging.new(new_logger) if defined? ActiveSupport::TaggedLogging

  if defined? ActiveRecord
    org_logger_active_record = ActiveRecord::Base.logger
    ActiveRecord::Base.logger = new_logger
  end

  if defined? Rails
    if Rails.respond_to? :logger=
      org_logger_rails = Rails.logger
      Rails.logger = new_logger
    end

    require 'rails/console/app'
    require 'rails/console/helpers'

    chuck('rails/console_methods').on_top
  end
end

Pry.hooks.add_hook :after_session, :rails do
  ActiveRecord::Base.logger = org_logger_active_record if org_logger_active_record
  Rails.logger = org_logger_rails if org_logger_rails
end
