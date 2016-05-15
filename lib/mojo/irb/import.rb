require_relative '../colour'

# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    $__mojo_gems ||= []

    def self.import(*args)
      args.each do |g|
        begin
          g, method = g.split('#')

          next if g.empty?

          __require g, true
          __run g, method
        rescue LoadError
          gem_name = g.split('/').first
          gems_ver = File.basename(Gem::RUBYGEMS_DIR)
          gems_lib = "#{ Gem::RUBYGEMS_DIR }/../gems/#{ gems_ver }/gems/*"

          gems = Dir[gems_lib].select { |dir| File.basename(dir) =~ /^#{ gem_name }-\d/ }
          $LOAD_PATH << "#{ gems.last }/lib" if gems.any?

          __require g
          __run g, method
        end
      end
    end

    private

    def self.__require(g, rethrow = false)
      $__mojo_gems << if require g
                        g.intern.green
                      else
                        g.intern.black(1)
                      end
    rescue LoadError
      rethrow ? raise(LoadError) : $__mojo_gems << g.intern.red
    end

    def self.__run(g, method = nil)
      return unless method

      # camelize
      klass = g.to_s.split('-', 2).first
      klass = klass.sub(/^[a-z\d]*/) { $&.capitalize }
      klass.gsub!(/(?:_|(\/))([a-z\d]*)/i) { "#{ $1 }#{ $2.capitalize }" }
      klass.gsub!('/', '::')

      Object.const_get(klass).send method if Kernel.const_defined? klass
    end
  end
end
