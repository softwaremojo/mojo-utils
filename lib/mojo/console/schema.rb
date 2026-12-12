# frozen_string_literal: true

require 'mojo/console/table'

module Mojo
  module Console
    # Summarises a table's schema as the database reports it, not as
    # schema.rb records it, so constraints added outside migrations and drift
    # between environments both show up.
    #
    # A section the adapter can't report says so instead of "None.", so a
    # missing listing is never mistaken for a table without constraints.
    module Schema
      include Tables

      # Uses Active Record's default connection unless +connection+ is given,
      # for inspecting a second database or one Active Record doesn't manage.
      def describe_table(name, connection: nil)
        return print_table_schema(connection, name.to_s) if connection

        unless defined? ::ActiveRecord::Base
          raise ArgumentError, 'Provide an Active Record connection'
        end

        ::ActiveRecord::Base.connection_pool.with_connection do |adapter|
          print_table_schema(adapter, name.to_s)
        end
      end

      private

      def print_table_schema(adapter, name)
        unless adapter.table_exists?(name)
          raise ArgumentError, "Table #{name.inspect} does not exist"
        end

        primary_key = Array(adapter.primary_key(name))
        primary_key_label = primary_key.empty? ? 'None.' : primary_key.join(', ')

        puts "Table: #{name}"
        puts "Primary key: #{primary_key_label}"
        print_schema_section 'Columns', schema_columns(adapter, name)
        print_schema_section 'Indexes', schema_indexes(adapter, name)
        print_schema_section 'Check constraints', schema_checks(adapter, name)
        print_schema_section 'Unique constraints', schema_uniques(adapter, name)
        print_schema_section 'Foreign keys', schema_foreign_keys(adapter, name)
        nil
      end

      def print_schema_section(title, rows)
        puts "\n#{title}"

        if rows.nil?
          puts 'Not supported by this adapter.'
        elsif rows.empty?
          puts 'None.'
        else
          table rows
        end
      end

      def schema_columns(adapter, name)
        adapter.columns(name).map do |column|
          { name: column.name, type: column.sql_type, nullable: column.null,
            default: column.default_function || column.default }
        end
      end

      def schema_indexes(adapter, name)
        schema_metadata(adapter, :indexes, name) do |index|
          { name: index.name, columns: Array(index.columns).join(', '),
            unique: index.unique, where: index.where }
        end
      end

      def schema_checks(adapter, name)
        return unless schema_supported?(adapter, :check_constraints)

        schema_metadata(adapter, :check_constraints, name) do |constraint|
          { name: constraint.name, expression: constraint.expression }
        end
      end

      def schema_uniques(adapter, name)
        return unless schema_supported?(adapter, :unique_constraints)

        schema_metadata(adapter, :unique_constraints, name) do |constraint|
          { name: constraint.name, columns: Array(constraint.column).join(', ') }
        end
      end

      def schema_foreign_keys(adapter, name)
        return unless schema_supported?(adapter, :foreign_keys)

        schema_metadata(adapter, :foreign_keys, name) do |key|
          { name: key.name, columns: Array(key.column).join(', '),
            references: key.to_table, target_columns: Array(key.primary_key).join(', '),
            on_update: key.on_update, on_delete: key.on_delete }
        end
      end

      # Older adapters lack newer predicates such as
      # +supports_unique_constraints?+, so a missing predicate counts as
      # unsupported rather than raising.
      def schema_supported?(adapter, feature)
        predicate = :"supports_#{feature}?"
        adapter.respond_to?(predicate) && adapter.public_send(predicate)
      end

      def schema_metadata(adapter, method, name, &)
        return unless adapter.respond_to?(method)

        adapter.public_send(method, name).map(&)
      rescue NotImplementedError
        nil
      end
    end
  end
end

Mojo.top_level.extend Mojo::Console::Schema
