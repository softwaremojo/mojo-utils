# frozen_string_literal: true

module Mojo
  module Console
    module Rails
      def sql(str = '')
        res = ::ActiveRecord::Base.connection.execute(str)
        res.entries.any? ? res.entries : res
      end

      module ActiveRecord
        def truncate
          connection.exec_query "TRUNCATE #{table_name} RESTART IDENTITY CASCADE"
        end
      end
    end

    if defined? ::Rails
      chuck('rails').on_top
      chuck('rails/active_record').on ActiveRecord::Base
    end
  end
end
