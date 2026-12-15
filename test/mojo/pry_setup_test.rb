# frozen_string_literal: true

require 'test_helper'
require 'active_record'

module Mojo
  class PrySetupTest < Test
    class Database < ActiveRecord::Base
      self.abstract_class = true
    end

    class Widget < Database
      self.table_name = 'widgets'
    end

    setup do
      Database.establish_connection(adapter: 'sqlite3', database: ':memory:')
      Database.lease_connection.create_table(:widgets) { it.string :name }
      Widget.create!(name: 'Sprocket')

      @fallback_calls = []
      @printer = Console::PrySetup.printer(->(*args) { @fallback_calls << args })
    end

    teardown { Database.remove_connection }

    test 'skips the echo after a shout' do
      assert_output('') { @printer.call($stdout, Mojo::DevNull, nil) }
      assert_empty @fallback_calls
    end

    test 'prints HTML-safe strings as strings marked as safe' do
      output = StringIO.new
      @printer.call(output, '<b>hi</b>'.html_safe, nil)

      assert_match(%r{<b>hi</b>.* \(HTML safe\)$}, output.string)
      assert_empty @fallback_calls
    end

    test 'shows a record, a relation and an array of records as a table' do
      [Widget.first, Widget.all, Widget.all.to_a].each do |value|
        assert_output(/\| id \| name +\|\n.*\| 1  \| Sprocket \|/m) do
          @printer.call($stdout, value, nil)
        end
      end

      assert_empty @fallback_calls
    end

    test 'hands everything else to the previous print hook' do
      [42, [], [Widget.first, 1]].each { @printer.call($stdout, it, nil) }

      assert_equal [42, [], [Widget.first, 1]], @fallback_calls.map(&:second)
    end

    test 'installs the commands and history aliases' do
      %w[pwd chdir dir copy ep clear h hg hG hr].each do |name|
        assert Pry.commands.find_command(name), "#{name} is not a Pry command"
      end
    end
  end
end
