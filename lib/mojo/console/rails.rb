# frozen_string_literal: true

require 'logger'

module Mojo
  module Console
    # Rails console conveniences, installed only when Rails is loaded.
    module Rails
      # Runs raw SQL. Returns the rows when there are any, so a quick query
      # reads as data; otherwise returns the adapter's result object.
      def sql(str = '')
        res = ::ActiveRecord::Base.connection.execute(str)
        res.entries.any? ? res.entries : res
      end

      # The original loggers are captured on first use, so logging can be
      # redirected or silenced during a session and then restored.
      def __loggers
        @__loggers ||= {
          rails: ::Rails.logger.clone,
          ar_base: ::ActiveRecord::Base.logger.clone,
          stdout: ActiveSupport::TaggedLogging.new(Logger.new($stdout))
        }
      end

      # Sends Rails and Active Record logs to the console, to see the SQL each
      # line runs.
      def log_to_stdout
        ::Rails.logger = __loggers[:stdout]
        ::ActiveRecord::Base.logger = __loggers[:stdout]
      end

      def original_logging
        ::Rails.logger = __loggers[:rails]
        ::ActiveRecord::Base.logger = __loggers[:ar_base]
      end

      def logging_off
        ::Rails.logger = ::ActiveRecord::Base.logger = nil
      end

      # Model-level helpers, extended onto every Active Record model.
      module ActiveRecord
        # Empties the model's table and resets its ids. The SQL is
        # PostgreSQL's, and CASCADE also empties every table that references
        # this one, so keep it to development data.
        def truncate
          connection.exec_query "TRUNCATE #{table_name} RESTART IDENTITY CASCADE"
        end
      end
    end
  end
end

if defined? Rails
  top_level.extend Mojo::Console::Rails
  ActiveRecord::Base.extend Mojo::Console::Rails::ActiveRecord
end
