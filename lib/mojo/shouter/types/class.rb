# frozen_string_literal: true

module Mojo
  module Shouter
    module Types
      refine Class do
        def __shout(_depth = 0, key: false)
          [self, key ? nil : superclass].compact.join ' < '
        end
      end
    end
  end
end
