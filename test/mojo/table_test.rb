# frozen_string_literal: true

require 'test_helper'

module Mojo
  class TableTest < Test
    Record = Struct.new(:attributes)

    test 'prints record attributes in column order without echoing the records' do
      records = [Record.new({ 'id' => 1, 'name' => 'Ada' })]
      result = :unset

      assert_output <<~TABLE do
        | id | name |
        |----|------|
        | 1  | Ada  |
      TABLE
        result = Mojo.top_level.table(records)
      end

      assert_nil result
    end

    test 'projects hash rows onto requested columns and aligns wide characters' do
      rows = [{ id: 8, name: '雪' }, { 'name' => 'Ada' }]

      assert_output <<~TABLE do
        | name | id |
        |------|----|
        | 雪   | 8  |
        | Ada  |    |
      TABLE
        Mojo.top_level.table(rows, fields: %i[name id])
      end
    end

    test 'keeps control characters inside a single safe cell' do
      assert_output(/a\\n\\e\[31mb/) do
        Mojo.top_level.table([{ text: "a\n\e[31mb" }])
      end
    end

    test 'prints a message when the collection has no rows' do
      assert_output("No records.\n") { Mojo.top_level.table([]) }
    end
  end
end
