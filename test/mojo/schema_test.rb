# frozen_string_literal: true

require 'test_helper'
require 'active_record'

module Mojo
  class SchemaTest < Test
    class Database < ActiveRecord::Base
      self.abstract_class = true
    end

    setup do
      Database.establish_connection(adapter: 'sqlite3', database: ':memory:')
      @connection = Database.lease_connection

      @connection.create_table(:users)
      @connection.create_table(:orders) do |table|
        table.references :user, foreign_key: { on_delete: :cascade }
        table.integer :amount, null: false, default: 0
        table.index %i[user_id amount], unique: true
        table.check_constraint 'amount >= 0', name: 'nonnegative_amount'
      end
    end

    teardown { Database.remove_connection }

    test 'describes the live schema using adapter metadata' do
      result = :unset
      stdout, = capture_io do
        result = Mojo.top_level.describe_table(:orders, connection: @connection)
      end

      assert_nil result
      assert_match(/^Table: orders$/, stdout)
      assert_match(/Primary key: id/, stdout)
      assert_match(/amount +\| INTEGER +\| false +\| 0/, stdout)
      assert_match(/index_orders_on_user_id_and_amount .*user_id, amount .*true/, stdout)
      assert_match(/nonnegative_amount .*amount >= 0/, stdout)
      assert_match(/user_id .*users .*id .*cascade/, stdout)
    end

    test 'distinguishes empty listings from unsupported metadata' do
      stdout, = capture_io do
        Mojo.top_level.describe_table(:users, connection: @connection)
      end

      assert_match(/Indexes\nNone\./, stdout)
      assert_match(/Check constraints\nNone\./, stdout)
      assert_match(/Unique constraints\nNot supported by this adapter\./, stdout)
    end

    test 'treats a missing capability check as unsupported' do
      adapter = Class.new(SimpleDelegator) do
        def respond_to_missing?(name, include_private = false)
          name != :supports_unique_constraints? && super
        end

        def method_missing(name, ...)
          raise NoMethodError, "undefined method '#{name}'" if
            name == :supports_unique_constraints?

          super
        end
      end.new(@connection)

      stdout, = capture_io do
        Mojo.top_level.describe_table(:orders, connection: adapter)
      end

      assert_match(/Unique constraints\nNot supported by this adapter\./, stdout)
      assert_match(/Foreign keys\n\|/, stdout)
    end

    test 'reports a missing table by name' do
      error = assert_raises(ArgumentError) do
        Mojo.top_level.describe_table(:missing, connection: @connection)
      end

      assert_match(/missing/, error.message)
    end
  end
end
