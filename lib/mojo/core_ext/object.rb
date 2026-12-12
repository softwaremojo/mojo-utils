# frozen_string_literal: true

module Mojo
  module CoreExt
    # Introspection and conditional tapping, available on every object so they
    # work on whatever value is in hand at the prompt.
    module Object
      # The singleton class, from before Ruby had +singleton_class+. Kept as
      # the familiar name for wrapping class and per-object methods, as in
      # +User.eigenclass.before(:find)+.
      def eigenclass
        class << self
          self
        end
      end

      # The methods an object adds beyond Object and Module, sorted. Answers
      # "what can I call on this?" without paging through hundreds of
      # inherited methods.
      def interesting_methods
        if instance_of? ::Module
          (singleton_methods + instance_methods).uniq.sort
        else
          (public_methods - ::Object.methods - ::Module.methods).sort
        end
      end
      alias im interesting_methods

      # Yields self when a condition holds, then returns self either way, so a
      # side effect such as logging or +shout+ can sit in a method chain
      # without changing its result.
      #
      # The condition can be a value, a predicate name (sent with +try+, so a
      # missing method counts as false) or a proc evaluated against self. With
      # no argument, the receiver's own truthiness is the condition.
      def tap_if(*args)
        if args.empty?
          yield self if self
          return self
        end

        case args[0]
        when Proc   then yield self if instance_exec(&args[0])
        when Symbol then yield self if try(*args)
        else             yield self if args[0]
        end

        self
      end

      # The inverse of +tap_if+: yields self when the condition doesn't hold.
      def tap_unless(*args)
        if args.empty?
          yield self unless self
          return self
        end

        case args[0]
        when Proc       then yield self unless instance_exec(&args[0])
        when Symbol     then yield self unless try(*args)
        when nil, false then yield self
        end

        self
      end
    end
  end
end

Object.prepend Mojo::CoreExt::Object
NilClass.prepend Mojo::CoreExt::Object
