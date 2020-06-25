# frozen_string_literal: true

require 'test_helper'

module CoreExt
  module Object
    class TapIfTest < Mojo::Test
      setup do
        @foobar = Minitest::Mock.new

        @result = nil

        @block = ->(obj) {
          @foobar.baz
          @result = obj
        }
      end

      test 'is a method on all objects' do
        assert_respond_to ::Object.new, :tap_if
        assert_respond_to ::Object, :tap_if
      end

      context 'when the receiver is truthy' do
        setup do
          @objects = [true, '', 1, [], {}, 0, :foo]
        end

        test 'executes the block' do
          @objects.each do |object|
            @foobar.expect :baz, :foobar
            object.tap_if(&@block)

            assert_mock @foobar
            assert @result
          end
        end

        test 'returns the receiver' do
          @objects.each do |object|
            @foobar.expect :baz, :foobar
            assert_equal object.object_id, object.tap_if(&@block).object_id
          end
        end
      end

      context 'when the receiver is falsey' do
        test 'does not execute the block' do
          [false, nil].each do |object|
            object.tap_if(&@block)

            assert_mock @foobar
            assert_nil @result
          end
        end

        test 'returns the receiver' do
          object = false

          assert_equal object.object_id, object.tap_if(&@block).object_id
        end
      end

      context 'when the method argument evaluates truthily' do
        setup do
          @objects = [[1, :positive?], [[], :empty?], [{ foo: :bar }, :key?, :foo]]
        end

        test 'executes the block' do
          @objects.each do |object, *args|
            @foobar.expect :baz, :foobar
            object.tap_if(*args, &@block)

            assert_mock @foobar
            assert_equal object, @result
          end
        end

        test 'returns the receiver' do
          @objects.each do |object, *args|
            @foobar.expect :baz, :foobar

            assert_equal object.object_id, object.tap_if(*args, &@block).object_id
          end
        end
      end

      context 'when the method argument evaluates falsily' do
        setup do
          @objects = [[1, :negative?], [[], :any?], [{ foo: :bar }, :key?, :baz]]
        end

        test 'does not execute the block' do
          @objects.each do |object, *args|
            object.tap_if(*args, &@block)

            assert_mock @foobar
            assert_nil @result
          end
        end

        test 'returns the receiver' do
          @objects.each do |object, *args|
            assert_equal object.object_id, object.tap_if(*args, &@block).object_id
          end
        end
      end

      context 'when the method argument is a lambda' do
        test 'executes the block if it evaluates truthily' do
          @foobar.expect :baz, :foobar
          'foo'.tap_if(-> { length == 3 }, &@block)

          assert_mock @foobar
          assert_equal 'foo', @result
        end

        test 'does not execute the block if it evaluates falsily' do
          'foo'.tap_if(-> { length == 4 }, &@block)

          assert_mock @foobar
          assert_nil @result
        end
      end

      context 'when the method is not defined' do
        test 'does not execute the block' do
          [[1, :foobar], [[], :foobar]].each do |object, *args|
            object.tap_if(*args, &@block)

            assert_mock @foobar
            assert_nil @result
          end
        end
      end
    end
  end
end
