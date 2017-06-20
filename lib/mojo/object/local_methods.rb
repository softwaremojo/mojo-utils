# frozen_string_literal: true

module Mojo
  module Object
    module LocalMethods
      def local_methods(obj = self)
        (obj.methods - obj.class.superclass.instance_methods).sort
      end
    end
  end
end

Object.class_exec { include Mojo::Object::LocalMethods }
