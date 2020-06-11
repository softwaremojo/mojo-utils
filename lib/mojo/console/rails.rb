# frozen_string_literal: true

if defined? ::Rails
  require 'mojo/console/active_record/truncate'

  module Mojo
    module Console
      module Rails
        def sql(str = '')
          res = ::ActiveRecord::Base.connection.execute(str)
          res.entries.any? ? res.entries : res
        end
      end
    end

    top_extend Console::Rails
  end
end
