# frozen_string_literal: true

module Mojo
  module Console
    module Grab
      def grab(lib_name, gem_name = nil)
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

    chuck(Grab).on_top
  end
end
