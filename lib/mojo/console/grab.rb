# frozen_string_literal: true

module Mojo
  module Console
    module Grab
      def grab(gem_name)
        require gem_name
      rescue LoadError
        gems_ver = File.basename(Gem::RUBYGEMS_DIR)
        gems_lib = "#{Gem::RUBYGEMS_DIR}/../gems/#{gems_ver}/gems/*"

        gems = Dir[gems_lib].select { |dir| File.basename(dir) =~ /^#{name}-\d/ }
        $LOAD_PATH << "#{gems.last}/lib" if gems.any?

        require gem_name
      end
    end

    chuck(Grab).on_top
  end
end
