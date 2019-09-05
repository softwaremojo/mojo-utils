# frozen_string_literal: true

module Mojo
  module Console
    module Prompt
      class << self
        def current_ruby
          Global.current_ruby ||= ENV['RBENV_VERSION'] || `rbenv version-name`.strip
        end

        def cwd
          Dir.pwd.sub(ENV['HOME'], '~')
        end
      end
    end
  end
end
