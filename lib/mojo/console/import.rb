# frozen_string_literal: true

require 'mojo/global'

using Rainbow

module Mojo
  module Console
    class << self
      def import(*args)
        args.each do |gem_name|
          begin
            gem_name, method = gem_name.split('#')

            next if gem_name.empty?

            __require gem_name, true
            __run gem_name, method
          rescue LoadError
            name = gem_name.split('/').first
            gems_ver = File.basename(Gem::RUBYGEMS_DIR)
            gems_lib = "#{Gem::RUBYGEMS_DIR}/../gems/#{gems_ver}/gems/*"

            gems = Dir[gems_lib].select { |dir| File.basename(dir) =~ /^#{name}-\d/ }
            $LOAD_PATH << "#{gems.last}/lib" if gems.any?

            __require gem_name
            __run gem_name, method
          end
        end
      end

      def print_imported_gems_report
        return unless Global.gems

        puts "Imported: #{Global.gems.join ', '}"
      end

      private

      def __require(gem_name, rethrow = false)
        Global.gems ||= []
        Global.gems << if require gem_name
                         gem_name.green
                       else
                         gem_name.black.bright
                       end
      rescue LoadError
        rethrow ? raise(LoadError) : Global.gems << gem_name.red
      end

      def __run(gem_name, method = nil)
        return unless method

        # camelize
        klass = gem_name.to_s.split('-', 2).first
        klass = klass.sub(/^[a-z\d]*/) { $&.capitalize }
        klass.gsub!(%r{(?:_|(/))([a-z\d]*)}i) { "#{Regexp.last_match(1)}#{Regexp.last_match(2).capitalize}" }
        klass.gsub!('/', '::')

        Object.const_get(klass).__send__ method if Kernel.const_defined? klass
      end
    end
  end
end
