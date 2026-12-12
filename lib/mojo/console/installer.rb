# frozen_string_literal: true

module Mojo
  module Console
    # Pulls a gem into the session, such as a profiler while debugging, without
    # editing the application's Gemfile.
    module Installer
      # Requires +lib_name+, installing +gem_name+ first when it can't be
      # loaded. The second require is best-effort: under Bundler a freshly
      # installed gem is still outside the bundle, and a failed helper
      # shouldn't end the session.
      def install(lib_name, gem_name = nil)
        gem_name ||= lib_name

        begin
          require lib_name
        rescue LoadError
          require 'rubygems/dependency_installer'

          Gem::DependencyInstaller.new.install gem_name
          require lib_name rescue nil # Well we tried
        end
      end
    end
  end
end

top_level.extend Mojo::Console::Installer
