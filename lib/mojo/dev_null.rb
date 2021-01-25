module Mojo
  module DevNull
    module_function

    def respond_to_missing?(method_name, include_private = false)
      true
    end

    def method_missing(method_name, *args, &block)
      self
    end
  end
end
