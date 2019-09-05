# frozen_string_literal: true

module Mojo
  module Console
    module Misc
      def gem_list(gem_name = nil)
        gems = Dir["#{Gem::RUBYGEMS_DIR}/../gems/#{File.basename(Gem::RUBYGEMS_DIR)}/gems/*"]
        g ? gems.grep(/#{gem_name}/i) : gems
      end
    end
  end
end
