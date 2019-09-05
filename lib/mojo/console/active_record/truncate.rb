# frozen_string_literal: true

module Mojo
  module Console
    module ActiveRecord
      module Truncate
        def truncate
          if klass = "#{name}Version".safe_constantize
            connection.exec_query "TRUNCATE #{klass.table_name} RESTART IDENTITY"
          end

          connection.exec_query "TRUNCATE #{table_name} RESTART IDENTITY CASCADE"
        end
      end
    end
  end
end

::ActiveRecord::Base.extend Mojo::Console::ActiveRecord::Truncate
