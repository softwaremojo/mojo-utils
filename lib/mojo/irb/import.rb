# frozen_string_literal: true

require_relative '../colour'
require_relative '../global'

module Mojo
  module IRB
    Mojo::Global.gems ||= []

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

      private

      def __require(gem_name, rethrow = false)
        Global.gems << if require gem_name
                         gem_name.to_sym.green
                       else
                         gem_name.to_sym.black(1)
                       end
      rescue LoadError
        rethrow ? raise(LoadError) : Global.gems << gem_name.to_sym.red
      end

      def __run(gem_name, method = nil)
        return unless method

        # camelize
        klass = gem_name.to_s.split('-', 2).first
        klass = klass.sub(/^[a-z\d]*/) { $&.capitalize }
        klass.gsub!(%r{(?:_|(/))([a-z\d]*)}i) { "#{Regexp.last_match(1)}#{Regexp.last_match(2).capitalize}" }
        klass.gsub!('/', '::')

        Object.const_get(klass).send method if Kernel.const_defined? klass
      end
    end
  end
end
