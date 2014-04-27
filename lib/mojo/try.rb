module Mojo
  module Try
    def try(method, *args)
      send method, *args if respond_to? method
    end
  end
end

Object.class_exec { include Mojo::Try }
