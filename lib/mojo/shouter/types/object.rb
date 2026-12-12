# frozen_string_literal: true

module Mojo
  module Shouter
    # Refinements that teach each type how to render inside a shout. They're
    # refinements so +__shout+ exists only where Shouter activates them, not on
    # every object in the application being debugged.
    #
    # Anything without a more specific rendering goes through its JSON form, so
    # models and structs show their data rather than an object id. If +as_json+
    # recurses forever, the instance variables are shown instead.
    module Types
      refine Object do
        def __shout(depth = 0, *)
          as_json.__shout depth
        end

        def as_json(options = nil)
          super
        rescue SystemStackError
          instance_values
        end
      end
    end
  end
end
