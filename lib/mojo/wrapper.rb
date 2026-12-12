# frozen_string_literal: true

module Mojo
  # Wraps existing methods in a block that receives the original method, its
  # arguments, its block and the receiver. That allows tracing or patching
  # code you don't own without editing it. It works for instance methods,
  # class methods and module functions, and a method can be wrapped more than
  # once.
  #
  # Each wrap prepends a small anonymous module that redefines the method, so
  # the original stays untouched further up the ancestor chain, where +super+
  # reaches it. Wrapping again prepends another layer on top.
  #
  # The idea was inspired by Erik Veenstra's Ruby Monitor-Functions
  # (http://www.erikveen.dds.nl/monitorfunctions/); no code is shared.
  module Wrapper
    def wrap(*method_names, &callback)
      Wrapper.validate!(method_names, callback).each do |name|
        Wrapper.targets(self, name).each do |target|
          target.prepend Wrapper.layer(target, name, callback)
        end
      end
    end

    def before(*method_names, &)
      around(*method_names, before: true, &)
    end

    def after(*method_names, &)
      around(*method_names, after: true, &)
    end

    # Runs the block before or after the method, or both, without changing its
    # result. The block receives the receiver, method name, arguments and
    # block, which is usually all tracing needs.
    def around(*method_names, before: false, after: false, &callback)
      Wrapper.validate!(method_names, callback).each do |name|
        wrap(name) do |original, args, block, receiver|
          callback.call(receiver, name, args, block) if before
          result = original&.call(*args, &block)
          callback.call(receiver, name, args, block) if after
          result
        end
      end
    end

    # The helpers are Wrapper's own singleton methods, so they never become
    # methods on the modules Wrapper is mixed into, where they could clash
    # with the code being wrapped.
    class << self
      def validate!(method_names, callback)
        method_names = method_names.flatten
        raise ArgumentError, 'method_name is missing' if method_names.empty?
        raise ArgumentError, 'block is missing' unless callback

        method_names
      end

      # A module_function exists twice: as a private instance method and as a
      # public method on the module itself. Wrap whichever copies exist, so
      # callers of either see the wrapper.
      def targets(mod, name)
        return [mod] if mod.is_a?(Class)

        singleton = mod.singleton_class.method_defined?(name)
        instance = mod.method_defined?(name) || mod.private_method_defined?(name)

        [(mod if instance || !singleton), (mod.singleton_class if singleton)].compact
      end

      # The layer finds the original through its own position in the ancestor
      # chain, so stacked layers each call the one beneath them. A method that
      # doesn't exist yet has no original, and the callback gets nil.
      def layer(target, name, callback)
        visibility = visibility(target, name)

        Module.new do |layer|
          method = proc do |*args, &block|
            original = layer.instance_method(name).bind(self).super_method
            callback.call(original, args, block, self)
          end
          # Lets keyword arguments travel through the args array to the original.
          method.ruby2_keywords

          define_method(name, &method)
          send(visibility, name)
        end
      end

      private

      # The wrapper keeps the original's visibility, so a wrapped private
      # method stays private.
      def visibility(target, name)
        if target.private_method_defined?(name) then :private
        elsif target.protected_method_defined?(name) then :protected
        else :public
        end
      end
    end
  end
end

Module.include Mojo::Wrapper
