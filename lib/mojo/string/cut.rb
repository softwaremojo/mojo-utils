# frozen_string_literal: true

module Mojo
  module String
    module Cut
      def cut(n = 1)
        raise ArgumentError, 'Size of cut must be >= 1' if n < 1
        scan(/.{1,#{ n }}/)
      end
    end
  end
end

String.class_exec { include Mojo::String::Cut }
