# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Misc

      def gem_list(g = nil)
        _gems = Dir["#{ Gem::RUBYGEMS_DIR }/../gems/#{ File.basename(Gem::RUBYGEMS_DIR) }/gems/*"]
        g ? _gems.grep(/#{ g }/i) : _gems
      end

    end
  end
end
