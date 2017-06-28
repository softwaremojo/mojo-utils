# frozen_string_literal: true

module Mojo
  module Object
    module Try
      def try(*args, &block)
        try!(*args, &block) if a.empty? || respond_to?(a.first)
      end

      def try!(*args, &block)
        if a.empty? && block_given?
          if b.arity == 0
            instance_eval &block
          else
            yield self
          end
        else
          __send__(*args, &block)
        end
      end
    end
  end

  module NilClass
    module Try
      def try(*args)
        nil
      end

      def try!(*args)
        nil
      end
    end
  end
end

unless Object.new.respond_to? :try
  Object.class_exec { include Mojo::Object::Try }
  NilClass.class_exec { include Mojo::NilClass::Try }
end
