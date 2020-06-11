# frozen_string_literal: true

require 'mojo/object/eigenclass'

module Mojo
  # Erik Veen's Meta-Meta-Programming
  # http://www.erikveen.dds.nl/monitorfunctions/
  module Module
    module Metameta
      def wrap(*method_names) # rubocop:disable Metrics/MethodLength
        raise ArgumentError, 'method is missing' if method_names.empty?
        raise ArgumentError, 'block is missing'  unless block_given?

        Thread.exclusive do
          method_names.flatten.each do |method_name|
            count = Module.module_eval do
              @_wm_count_ ||= 0
              @_wm_count_  += 1
            end

            module_eval <<~CODE, __FILE__, __LINE__ + 1

              # Get the method which is to be wrapped.
              method = instance_method(:"#{method_name}") rescue nil

              # But it shouldn't be defined in a super class...
              if method.to_s != "#<UnboundMethod: #{self}##{method_name}>"
                method = nil
              end

              if method.nil? and ($VERBOSE or $DEBUG)
                $stderr.puts "Wrapping a non-existing method " +
                             "[#{self}##{method_name}]."
              end

              # Store the method-to-be-wrapped and the wrapping block.
              define_method(:"_wm_previous_#{method_name}_#{count}_") do
                [method, block]
              end

              # Avoid this stupid "warning: method redefined".
              unless :#{method_name} == :initialize
                undef_method(:"#{method_name}") rescue nil
              end

              # Define __class__ and __kind_of__.
              define_method(:__class__) do
                Object.instance_method(:class).bind(self).call
              end

              define_method(:__kind_of__) do |s|
                Object.instance_method(:"kind_of?").bind(self).call(s)
              end

              # Define the new method.
              def #{method_name}(*args, &blk)
                if self.__kind_of__(Module)
                  context = metaclass
                else
                  context = self.__class__
                end

                # Retrieve the previously stored method-to-be-wrapped (old),
                # as well as the wrapping block (new).
                # Note: An UnboundMethod of self.superclass.metaclass can't be
                # bound to self.metaclass, so we "walk up" the class hierarchy.
                previous = context.instance_method(:"_wm_previous_#{method_name}_#{count}_")

                begin
                  previous = previous.bind(zelf ||= self)
                rescue TypeError => e
                  retry if zelf = zelf.superclass
                end

                old, new = previous.call

                # If there's no method-to-be-wrapped in the current class, we
                # should look for it in the superclass.
                old ||= context.superclass.instance_method(:"#{method_name}") rescue nil

                # Since old is an unbound method, we should bind it.
                # Note: An UnboundMethod of self.superclass.metaclass can't be
                # bound to self.metaclass, so we "walk up" the class hierarchy.
                begin
                  old &&= old.bind(zelf ||= self)
                rescue TypeError => e
                  retry if zelf = zelf.superclass
                end

                # Finally...
                new.call(old, args, blk, self)
              end
            CODE
          end
        end
      end

      # Since adding code at the beginning or at the
      # end of an instance method is very common, we
      # simplify this by providing the next methods.

      def before(*method_names, &block)
        before_and_after(true, false, *method_names, &block)
      end

      def after(*method_names, &block)
        before_and_after(false, true, *method_names, &block)
      end

      def before_and_after(do_before, do_after, *method_names)
        method_names.flatten.each do |method|
          wrap method do |meth, args, blk, obj|
            yield(obj, method, args, blk) if do_before
            res = meth.call(*args, &blk) if meth
            yield(obj, method, args, blk) if do_after
            res
          end
        end
      end
    end

  end

  maybe_include Module::Metameta
end
