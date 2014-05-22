# :nodoc:
module Mojo
  # :nodoc:
  module Object
    # :nodoc:
    module Try

      def try(*args, &block)
        if args.empty? && block_given?
          yield self
        else
          public_send(*args, &block) if respond_to? args.first
        end
      end

    end
  end
end

Object.class_exec { include Mojo::Object::Try }
